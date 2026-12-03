#  Copyright (c) 2024: PSR, CCEE (Câmara de Comercialização de Energia  
#      Elétrica), and contributors
#  This Source Code Form is subject to the terms of the Mozilla Public
#  License, v. 2.0. If a copy of the MPL was not distributed with this
#  file, You can obtain one at https://mozilla.org/MPL/2.0/.
#############################################################################
# IARA
# See https://github.com/psrenergy/IARA.jl
#############################################################################
"""
    build_clearing_outputs(inputs::Inputs)

Build the outputs for the clearing subproblem.
"""
function build_clearing_outputs(
    inputs::Inputs;
    nash_equilibrium_iteration::Int = 0,
)
    run_time_options = RunTimeOptions(; nash_equilibrium_iteration)
    # TODO: this should be handled inside initialize_outputs()
    # but it probably requires another value in the RunTime_ClearingSubproblem enum
    heuristic_bids_outputs = Outputs()
    if generate_heuristic_bids_for_clearing(inputs)
        if any_elements(inputs, BiddingGroup)
            initialize_heuristic_bids_outputs(inputs, heuristic_bids_outputs, run_time_options)
        end
        if use_virtual_reservoirs(inputs)
            initialize_virtual_reservoir_bids_outputs(inputs, heuristic_bids_outputs, run_time_options)
        end
    end
    if validate_bidding_group_bids(inputs)
        initialize_bid_price_limit_outputs(
            inputs,
            heuristic_bids_outputs,
            run_time_options,
        )
        initialize_bid_validation_outputs(
            inputs,
            heuristic_bids_outputs,
            run_time_options,
        )
    end

    run_time_options = RunTimeOptions(;
        nash_equilibrium_iteration,
        clearing_model_subproblem = RunTime_ClearingSubproblem.EX_ANTE_PHYSICAL,
    )
    ex_ante_physical_outputs = initialize_outputs(inputs, run_time_options)

    run_time_options = RunTimeOptions(;
        nash_equilibrium_iteration,
        clearing_model_subproblem = RunTime_ClearingSubproblem.EX_ANTE_COMMERCIAL,
    )
    ex_ante_commercial_outputs = initialize_outputs(inputs, run_time_options)

    run_time_options = RunTimeOptions(;
        nash_equilibrium_iteration,
        clearing_model_subproblem = RunTime_ClearingSubproblem.EX_POST_PHYSICAL,
    )
    ex_post_physical_outputs = initialize_outputs(inputs, run_time_options)
    if use_virtual_reservoirs(inputs)
        initialize_virtual_reservoir_inflow_energy_arrival_output(
            ex_post_physical_outputs,
            inputs,
            run_time_options,
        )
    end

    run_time_options = RunTimeOptions(;
        nash_equilibrium_iteration,
        clearing_model_subproblem = RunTime_ClearingSubproblem.EX_POST_COMMERCIAL,
    )
    ex_post_commercial_outputs = initialize_outputs(inputs, run_time_options)

    run_time_options = RunTimeOptions(; nash_equilibrium_iteration, force_all_subscenarios = true)

    if any_elements(inputs, BiddingGroup; filters = [has_generation_besides_virtual_reservoirs])
        if construction_type_ex_post_commercial(inputs) != Configurations_ConstructionType.SKIP &&
           construction_type_ex_post_commercial(inputs) != Configurations_ConstructionType.COST_BASED
            # Initialize the outputs for the ex-post bids in COMMERICIAL problem.
            initialiaze_bids_ex_post_outputs(inputs, ex_post_commercial_outputs, run_time_options)
        elseif construction_type_ex_post_physical(inputs) != Configurations_ConstructionType.SKIP &&
               construction_type_ex_post_physical(inputs) != Configurations_ConstructionType.COST_BASED
            # Initialize the outputs for the ex-post bids in PHYSICAL problem.
            initialiaze_bids_ex_post_outputs(inputs, ex_post_physical_outputs, run_time_options)
        end
    end

    return heuristic_bids_outputs,
    ex_ante_physical_outputs,
    ex_ante_commercial_outputs,
    ex_post_physical_outputs,
    ex_post_commercial_outputs
end

"""
    finalize_clearing_outputs!(heuristic_bids_outputs::Outputs, ex_ante_physical_outputs::Outputs, ex_ante_commercial_outputs::Outputs, ex_post_physical_outputs::Outputs, ex_post_commercial_outputs::Outputs)

Finalize the outputs for the clearing subproblem.
"""
function finalize_clearing_outputs!(
    heuristic_bids_outputs::Outputs,
    ex_ante_physical_outputs::Outputs,
    ex_ante_commercial_outputs::Outputs,
    ex_post_physical_outputs::Outputs,
    ex_post_commercial_outputs::Outputs,
)
    finalize_outputs!(heuristic_bids_outputs)
    finalize_outputs!(ex_ante_physical_outputs)
    finalize_outputs!(ex_ante_commercial_outputs)
    finalize_outputs!(ex_post_physical_outputs)
    finalize_outputs!(ex_post_commercial_outputs)

    return nothing
end

"""
    fix_discrete_variables_from_previous_problem!(inputs::Inputs, run_time_options::RunTimeOptions, model::JuMP.Model, period::Int, scen::Int)

Fix discrete variables from the previous problem.
"""
function fix_discrete_variables_from_previous_problem!(
    inputs::Inputs,
    run_time_options::RunTimeOptions,
    model::JuMP.Model,
    period::Int,
    scen::Int,
)
    relax_integrality(model)
    for symbol in run_time_options.clearing_integer_variables_in_model
        previous_problem_integer_values = read_serialized_clearing_variable(
            inputs,
            RunTime_ClearingSubproblem.EX_ANTE_PHYSICAL,
            symbol;
            period = period,
            scenario = scen,
        )
        fix.(
            model[symbol],
            previous_problem_integer_values;
            force = true,
        )
    end

    return nothing
end

"""
    serialize_clearing_variables(outputs::Outputs, inputs::Inputs, run_time_options::RunTimeOptions, simulation_results::SimulationResultsFromPeriodScenario; period::Int, scenario::Int)

Serialize clearing variables.
"""
function serialize_clearing_variables(
    outputs::Outputs,
    inputs::Inputs,
    run_time_options::RunTimeOptions,
    simulation_results::SimulationResultsFromPeriodScenario;
    period::Int,
    scenario::Int,
)
    temp_path = if run_mode(inputs) == RunMode.SINGLE_PERIOD_MARKET_CLEARING
        output_path(inputs, run_time_options)
    else
        temp_path = joinpath(path_case(inputs), "temp")
        if !isdir(temp_path)
            mkdir(temp_path)
        end
        temp_path
    end
    serialized_file_name =
        joinpath(temp_path, "$(run_time_options.clearing_model_subproblem)_period_$(period)_scenario_$(scenario).json")

    data_to_serialize = Dict{Symbol, Any}()
    for symbol in outputs.list_of_symbols_to_serialize
        data_to_serialize[symbol] = simulation_results.data[symbol]
    end

    Serialization.serialize(serialized_file_name, data_to_serialize)
    return nothing
end

"""
    serialize_heuristic_bids(inputs::Inputs, quantity_bid::Array{Float64, 4}, price_bid::Array{Float64, 4}; period::Int, scenario::Int)

Serialize heuristic bids.
"""
function serialize_heuristic_bids(
    inputs::Inputs,
    quantity_bid::Array{Float64, 4},
    price_bid::Array{Float64, 4};
    period::Int,
    scenario::Int,
)
    temp_path = joinpath(path_case(inputs), "temp")
    if !isdir(temp_path)
        mkdir(temp_path)
    end
    serialized_file_name =
        joinpath(temp_path, "heuristic_bids_period_$(period)_scenario_$(scenario).json")

    data_to_serialize = Dict{Symbol, Any}()
    data_to_serialize[:quantity_bid] = quantity_bid
    data_to_serialize[:price_bid] = price_bid

    Serialization.serialize(serialized_file_name, data_to_serialize)
    return nothing
end

"""
    serialize_virtual_reservoir_heuristic_bids(inputs::Inputs, quantity_bid::Array{Float64, 3}, price_bid::Array{Float64, 3}; period::Int, scenario::Int)   

Serialize virtual reservoir heuristic bids.
"""
function serialize_virtual_reservoir_heuristic_bids(
    inputs::Inputs,
    quantity_bid::Array{Float64, 3},
    price_bid::Array{Float64, 3};
    period::Int,
    scenario::Int,
)
    temp_path = joinpath(path_case(inputs), "temp")
    if !isdir(temp_path)
        mkdir(temp_path)
    end
    serialized_file_name =
        joinpath(temp_path, "virtual_reservoir_heuristic_bids_period_$(period)_scenario_$(scenario).json")

    data_to_serialize = Dict{Symbol, Any}()
    data_to_serialize[:quantity_bid] = quantity_bid
    data_to_serialize[:price_bid] = price_bid

    Serialization.serialize(serialized_file_name, data_to_serialize)
    return nothing
end

"""
    serialize_bidding_group_supply_function_equilibrium_bids(inputs::Inputs, quantity_bid::Array{Float64, 4}, price_bid::Array{Float64, 4}; period::Int, scenario::Int)

Serialize bidding group supply function equilibrium bids.

These are written to their own files, separate from the heuristic bids, because the supply function equilibrium reads
the heuristic bids as its input. Overwriting them would make the mode non-idempotent.
"""
function serialize_bidding_group_supply_function_equilibrium_bids(
    inputs::Inputs,
    quantity_bid::Array{Float64, 4},
    price_bid::Array{Float64, 4};
    period::Int,
    scenario::Int,
)
    temp_path = joinpath(path_case(inputs), "temp")
    if !isdir(temp_path)
        mkdir(temp_path)
    end
    serialized_file_name =
        joinpath(temp_path, "bidding_group_sfe_bids_period_$(period)_scenario_$(scenario).json")

    data_to_serialize = Dict{Symbol, Any}()
    data_to_serialize[:quantity_bid] = quantity_bid
    data_to_serialize[:price_bid] = price_bid

    Serialization.serialize(serialized_file_name, data_to_serialize)
    return nothing
end

"""
    serialize_virtual_reservoir_supply_function_equilibrium_bids(inputs::Inputs, quantity_bid::Array{Float64, 3}, price_bid::Array{Float64, 3}; period::Int, scenario::Int)

Serialize virtual reservoir supply function equilibrium bids.
"""
function serialize_virtual_reservoir_supply_function_equilibrium_bids(
    inputs::Inputs,
    quantity_bid::Array{Float64, 3},
    price_bid::Array{Float64, 3};
    period::Int,
    scenario::Int,
)
    temp_path = joinpath(path_case(inputs), "temp")
    if !isdir(temp_path)
        mkdir(temp_path)
    end
    serialized_file_name =
        joinpath(temp_path, "virtual_reservoir_sfe_bids_period_$(period)_scenario_$(scenario).json")

    data_to_serialize = Dict{Symbol, Any}()
    data_to_serialize[:quantity_bid] = quantity_bid
    data_to_serialize[:price_bid] = price_bid

    Serialization.serialize(serialized_file_name, data_to_serialize)
    return nothing
end

"""
    read_serialized_clearing_variable(inputs::Inputs, clearing_model_subproblem::RunTime_ClearingSubproblem.T, symbol_to_read::Symbol; period::Int, scenario::Int)

Read serialized clearing variable.
"""
function read_serialized_clearing_variable(
    inputs::Inputs,
    clearing_model_subproblem::RunTime_ClearingSubproblem.T,
    symbol_to_read::Symbol;
    period::Int,
    scenario::Int,
    temp_path = "",
)
    if isempty(temp_path)
        temp_path =
            if run_mode(inputs) == RunMode.SINGLE_PERIOD_MARKET_CLEARING ||
               run_mode(inputs) == RunMode.SINGLE_PERIOD_HEURISTIC_BID
                path_case(inputs)
            else
                joinpath(path_case(inputs), "temp")
            end
    end
    serialized_file_name =
        joinpath(temp_path, "$(clearing_model_subproblem)_period_$(period)_scenario_$(scenario).json")

    if !isfile(serialized_file_name)
        error_message = "File $serialized_file_name not found."
        if run_mode(inputs) == RunMode.SINGLE_PERIOD_MARKET_CLEARING
            error_message *= " In single period market clearing, make sure the previous period has been solved, and the .json files have been copied from the previous execution's output directory."
        end
        error(error_message)
    end

    data = Serialization.deserialize(serialized_file_name)

    return data[symbol_to_read]
end

"""
    read_serialized_heuristic_bids(inputs::Inputs; period::Int, scenario::Int)

Read serialized heuristic bids.
"""
function read_serialized_heuristic_bids(
    inputs::Inputs;
    period::Int,
    scenario::Int,
)
    temp_path = joinpath(path_case(inputs), "temp")
    serialized_file_name =
        joinpath(temp_path, "heuristic_bids_period_$(period)_scenario_$(scenario).json")
    data = Serialization.deserialize(serialized_file_name)

    return data[:quantity_bid], data[:price_bid]
end

"""
    read_serialized_virtual_reservoir_heuristic_bids(inputs::Inputs; period::Int, scenario::Int)

Read serialized virtual reservoir heuristic bids.
"""
function read_serialized_virtual_reservoir_heuristic_bids(
    inputs::Inputs;
    period::Int,
    scenario::Int,
)
    temp_path = joinpath(path_case(inputs), "temp")
    serialized_file_name =
        joinpath(temp_path, "virtual_reservoir_heuristic_bids_period_$(period)_scenario_$(scenario).json")

    data = Serialization.deserialize(serialized_file_name)

    return data[:quantity_bid], data[:price_bid]
end

"""
    read_serialized_bidding_group_supply_function_equilibrium_bids(inputs::Inputs; period::Int, scenario::Int)

Read serialized bidding group supply function equilibrium bids.
"""
function read_serialized_bidding_group_supply_function_equilibrium_bids(
    inputs::Inputs;
    period::Int,
    scenario::Int,
)
    temp_path = joinpath(path_case(inputs), "temp")
    serialized_file_name =
        joinpath(temp_path, "bidding_group_sfe_bids_period_$(period)_scenario_$(scenario).json")
    data = Serialization.deserialize(serialized_file_name)

    return data[:quantity_bid], data[:price_bid]
end

"""
    read_serialized_virtual_reservoir_supply_function_equilibrium_bids(inputs::Inputs; period::Int, scenario::Int)

Read serialized virtual reservoir supply function equilibrium bids.
"""
function read_serialized_virtual_reservoir_supply_function_equilibrium_bids(
    inputs::Inputs;
    period::Int,
    scenario::Int,
)
    temp_path = joinpath(path_case(inputs), "temp")
    serialized_file_name =
        joinpath(temp_path, "virtual_reservoir_sfe_bids_period_$(period)_scenario_$(scenario).json")

    data = Serialization.deserialize(serialized_file_name)

    return data[:quantity_bid], data[:price_bid]
end

"""
    construction_type(inputs::Inputs, run_time_options::RunTimeOptions)

Determine the clearing model type.
"""
function construction_type(inputs::Inputs, run_time_options::RunTimeOptions)
    # Overwrite the construction type if the run mode is reference curve
    if is_reference_curve(inputs, run_time_options)
        return Configurations_ConstructionType.COST_BASED
    end

    if is_ex_ante_problem(run_time_options)
        if is_physical_problem(run_time_options)
            return construction_type_ex_ante_physical(inputs)
        elseif is_commercial_problem(run_time_options)
            return construction_type_ex_ante_commercial(inputs)
        end
    elseif is_ex_post_problem(run_time_options)
        if is_physical_problem(run_time_options)
            return construction_type_ex_post_physical(inputs)
        elseif is_commercial_problem(run_time_options)
            return construction_type_ex_post_commercial(inputs)
        end
    end
end

"""
    skip_clearing_subproblem(inputs::Inputs, run_time_options::RunTimeOptions)

Check if the clearing subproblem should be skipped.
"""
function skip_clearing_subproblem(inputs::Inputs, run_time_options::RunTimeOptions)
    return construction_type(inputs, run_time_options) == Configurations_ConstructionType.SKIP
end

is_mincost(inputs::Inputs) = is_mincost(inputs, RunTimeOptions())

function is_mincost(inputs::Inputs, run_time_options::RunTimeOptions)
    # Check if the run mode is TRAIN_MIN_COST or MIN_COST
    # Or if we want to initialize the Nash equilibrium with a heuristic min-cost solution
    return run_mode(inputs) == RunMode.TRAIN_MIN_COST || run_mode(inputs) == RunMode.MIN_COST ||
           (
               max_rev_equilibrium_bid_initialization(inputs) ==
               Configurations_MaxRevEquilibriumBidInitialization.PARAMETERIZED_HEURISTIC_BIDS &&
               run_time_options.is_nash_equilibrium_initialization
           )
end

"""
    is_ex_post_problem(run_time_options::RunTimeOptions)

Check if the problem is ex-post.
"""
function is_ex_post_problem(run_time_options::RunTimeOptions)
    return run_time_options.clearing_model_subproblem == RunTime_ClearingSubproblem.EX_POST_PHYSICAL ||
           run_time_options.clearing_model_subproblem == RunTime_ClearingSubproblem.EX_POST_COMMERCIAL
end

"""
    is_ex_ante_problem(run_time_options::RunTimeOptions)

Check if the problem is ex-ante.
"""
function is_ex_ante_problem(run_time_options::RunTimeOptions)
    return run_time_options.clearing_model_subproblem == RunTime_ClearingSubproblem.EX_ANTE_PHYSICAL ||
           run_time_options.clearing_model_subproblem == RunTime_ClearingSubproblem.EX_ANTE_COMMERCIAL
end

"""
    is_commercial_problem(run_time_options::RunTimeOptions)

Check if the problem is commercial.
"""
function is_commercial_problem(run_time_options::RunTimeOptions)
    return run_time_options.clearing_model_subproblem == RunTime_ClearingSubproblem.EX_ANTE_COMMERCIAL ||
           run_time_options.clearing_model_subproblem == RunTime_ClearingSubproblem.EX_POST_COMMERCIAL
end

"""
    is_physical_problem(run_time_options::RunTimeOptions)

Check if the problem is physical.
"""
function is_physical_problem(run_time_options::RunTimeOptions)
    return run_time_options.clearing_model_subproblem == RunTime_ClearingSubproblem.EX_ANTE_PHYSICAL ||
           run_time_options.clearing_model_subproblem == RunTime_ClearingSubproblem.EX_POST_PHYSICAL
end

"""
    clearing_has_state_variables(inputs::Inputs, run_time_options::RunTimeOptions)

Check if the clearing has any representation that requires state variables.
"""
function clearing_has_state_variables(inputs::Inputs, run_time_options::RunTimeOptions)
    n_volume_states = number_of_elements(inputs, HydroUnit; filters = [operates_with_reservoir])
    if n_volume_states > 0
        return true
    end
    n_battery_states = number_of_elements(inputs, BatteryUnit)
    if n_battery_states > 0
        return true
    end
    return false
end

"""
    read_cuts_into_clearing_model!(
        model::ProblemModel, 
        inputs::Inputs, 
        run_time_options::RunTimeOptions, 
        period::Int
    )

Check if the clearing representation must read cuts. If so, it reads them.
"""
function read_cuts_into_clearing_model!(
    model::ProblemModel,
    inputs::Inputs,
    run_time_options::RunTimeOptions,
    period::Int,
)
    # Cyclic policy graphs read the cuts of every node at once and the clearing models are built
    # only once, so after the first period the cuts are already there. Reading them again only
    # adds duplicates and makes the cut selection slower at each period.
    if market_clearing_read_cuts_once_in_cyclic_graph(inputs) && cyclic_policy_graph(inputs) &&
       clearing_model_has_cuts(model)
        return nothing
    end
    if use_scaled_fcf_in_clearing(inputs)
        read_cuts_to_model!(model, inputs, run_time_options; current_period = period)
    elseif use_fcf_in_clearing(inputs, run_time_options)
        if !has_fcf_cuts_to_read(inputs)
            error("Construction type is COST_BASED, the problem has state variables and no cuts file was provided.")
        end
        read_cuts_to_model!(model, inputs, run_time_options; current_period = period)
    end
    return nothing
end

"""
    clearing_model_has_cuts(model::ProblemModel)

Check if any node of the clearing model's policy graph already has FCF cuts.
"""
function clearing_model_has_cuts(model::ProblemModel)
    return any(
        !isempty(node.bellman_function.global_theta.cuts) for
        node in values(model.policy_graph.nodes) if node.bellman_function !== nothing
    )
end

"""
    use_fcf_in_clearing(
        inputs::Inputs, 
        run_time_options::RunTimeOptions
    )

Check if the clearing representation must read cuts.
"""
function use_fcf_in_clearing(
    inputs::Inputs,
    run_time_options::RunTimeOptions,
)
    if construction_type(inputs, run_time_options) == Configurations_ConstructionType.COST_BASED &&
       clearing_has_state_variables(inputs, run_time_options)
        return true
    end
    return false
end

"""
    clearing_has_volume_variables(inputs::Inputs, run_time_options::RunTimeOptions)

Check if the clearing has volume variables.
"""
function clearing_has_volume_variables(inputs::Inputs, run_time_options::RunTimeOptions)
    if !is_market_clearing(inputs)
        return false
    end
    if number_of_elements(inputs, HydroUnit) == 0
        return false
    end
    return construction_type(inputs, run_time_options) != Configurations_ConstructionType.BID_BASED
end

function single_period_heuristic_bid_has_volume_variables(inputs::Inputs)
    if run_mode(inputs) != RunMode.SINGLE_PERIOD_HEURISTIC_BID
        return false
    end
    if number_of_elements(inputs, HydroUnit) == 0
        return false
    end
    return true
end

"""
    clearing_has_parp_variables(inputs::Inputs, run_time_options::RunTimeOptions)

Check if the clearing has PAR(p) normalized inflow state variables.
"""
function clearing_has_parp_variables(inputs::Inputs, run_time_options::RunTimeOptions)
    if !is_market_clearing(inputs)
        return false
    end
    if read_inflow_from_file(inputs)
        return false
    end
    if parp_max_lags(inputs) == 0
        return false
    end
    if number_of_elements(inputs, HydroUnit) == 0
        return false
    end
    return construction_type(inputs, run_time_options) != Configurations_ConstructionType.BID_BASED
end

"""
    clearing_has_physical_variables(inputs::Inputs)

Check if the market clearing has physical variables in at least one of its problems.
"""
function clearing_has_physical_variables(inputs::Inputs, run_time_options::RunTimeOptions)
    # Overwrite the construction type if the run mode is reference curve
    if is_reference_curve(inputs, run_time_options)
        return true
    end
    physical_variable_model_types = [
        Configurations_ConstructionType.COST_BASED,
        Configurations_ConstructionType.HYBRID,
    ]
    if construction_type_ex_ante_physical(inputs) in physical_variable_model_types ||
       construction_type_ex_ante_commercial(inputs) in physical_variable_model_types ||
       construction_type_ex_post_physical(inputs) in physical_variable_model_types ||
       construction_type_ex_post_commercial(inputs) in physical_variable_model_types
        return true
    else
        return false
    end
end

function serialize_virtual_reservoir_energy_account(
    inputs::Inputs,
    run_time_options::RunTimeOptions,
    energy_account::Vector{Vector{Float64}},
    period::Int,
    scenario::Int,
)
    temp_path = if run_mode(inputs) == RunMode.SINGLE_PERIOD_MARKET_CLEARING
        output_path(inputs, run_time_options)
    else
        temp_path = joinpath(path_case(inputs), "temp")
        if !isdir(temp_path)
            mkdir(temp_path)
        end
        temp_path
    end

    serialized_file_name =
        joinpath(temp_path, "virtual_reservoir_energy_account_period_$(period)_scenario_$(scenario).json")

    data_to_serialize = energy_account

    Serialization.serialize(serialized_file_name, data_to_serialize)
    return nothing
end

function read_serialized_virtual_reservoir_energy_account(inputs::Inputs, period::Int, scenario::Int)
    temp_path =
        if run_mode(inputs) == RunMode.SINGLE_PERIOD_MARKET_CLEARING ||
           run_mode(inputs) == RunMode.SINGLE_PERIOD_HEURISTIC_BID
            path_case(inputs)
        else
            joinpath(path_case(inputs), "temp")
        end
    serialized_file_name =
        joinpath(temp_path, "virtual_reservoir_energy_account_period_$(period)_scenario_$(scenario).json")

    if !isfile(serialized_file_name)
        error_message = "File $serialized_file_name not found."
        if run_mode(inputs) == RunMode.SINGLE_PERIOD_MARKET_CLEARING
            error_message *= " In single period market clearing, make sure the previous period has been solved, and the .json files have been copied from the previous execution's output directory."
        end
        error(error_message)
    end

    data = Serialization.deserialize(serialized_file_name)

    return data
end

"""
    serialize_parp_inflow(inputs::Inputs, inflow_values::Matrix{Float64}; period::Int, scenario::Int)

Serialize PAR(p) inflow expression values for use in subsequent clearing problems.
The inflow_values matrix should have dimensions [subperiods, hydro_units].
"""
function serialize_parp_inflow(
    inputs::Inputs,
    run_time_options::RunTimeOptions,
    inflow_values::Matrix{Float64};
    period::Int,
    scenario::Int,
    subscenario::Int,
)
    temp_path = joinpath(path_case(inputs), "temp")
    if !isdir(temp_path)
        mkdir(temp_path)
    end
    serialized_file_name =
        joinpath(temp_path, "parp_inflow_period_$(period)_scenario_$(scenario)")
    if is_ex_post_problem(run_time_options)
        serialized_file_name *= "_subscenario_$(subscenario)"
    end
    serialized_file_name *= ".json"

    # Change dimensions from [subperiods, hydro_units] to [hydro_units, subperiods]
    inflow_values = permutedims(inflow_values)

    # Convert from [hm3] to [m3/s]
    for subperiod in subperiods(inputs)
        inflow_values[:, subperiod] /=
            (m3_per_second_to_hm3_per_hour() * subperiod_duration_in_hours(inputs, subperiod))
    end

    Serialization.serialize(serialized_file_name, inflow_values)
    return nothing
end

"""
    deserialize_parp_inflow(inputs::Inputs; period::Int, scenario::Int)

Deserialize PAR(p) inflow expression values from a previous clearing problem.
Returns a matrix with dimensions [subperiods, hydro_units].
"""
function deserialize_parp_inflow(
    inputs::Inputs;
    period::Int,
    scenario::Int,
    subscenario::Optional{Int} = nothing,
)
    temp_path = if run_mode(inputs) == RunMode.SINGLE_PERIOD_MARKET_CLEARING
        path_case(inputs)
    else
        joinpath(path_case(inputs), "temp")
    end
    serialized_file_name =
        joinpath(temp_path, "parp_inflow_period_$(period)_scenario_$(scenario)")
    if !isnothing(subscenario)
        serialized_file_name *= "_subscenario_$(subscenario)"
    end
    serialized_file_name *= ".json"

    if !isfile(serialized_file_name)
        error_message = "File $serialized_file_name not found."
        error(error_message)
    end

    data = Serialization.deserialize(serialized_file_name)

    return data
end

"""
    scale_cuts(input_file::String, output_file::String, factor::Float64)

Read FCF cuts from input_file, multiply all intercepts and coefficients by factor (preserving states),
and save the result to output_file.
"""
function scale_cuts(input_file::String, output_file::String, factor::Float64)
    # Read the JSON file
    data = open(input_file, "r") do f
        return SDDP.JSON.parse(f)
    end

    # Make a deep copy to avoid modifying the original data
    scaled_data = deepcopy(data)

    # Iterate through all nodes
    for node_data in scaled_data
        # Scale single cuts
        for cut in get(node_data, "single_cuts", [])
            cut["intercept"] *= factor
            for (var, coef) in cut["coefficients"]
                cut["coefficients"][var] = coef * factor
            end
        end

        # Scale multi cuts if they exist
        for cut in get(node_data, "multi_cuts", [])
            cut["intercept"] *= factor
            for (var, coef) in cut["coefficients"]
                cut["coefficients"][var] = coef * factor
            end
        end

        # Scale risk set cuts if they exist
        for cut in get(node_data, "risk_set_cuts", [])
            cut["intercept"] *= factor
            for (var, coef) in cut["coefficients"]
                cut["coefficients"][var] = coef * factor
            end
        end
    end

    # SDDP.read_cuts_from_file reads with JSON.parsefile, which memory-maps the file and keeps the mapping until the
    # garbage collector finalizes it. On Windows a mapped file cannot be truncated, so rewriting a scaled cuts file
    # that an earlier clearing in the same session read fails with "Invalid argument". Collecting first releases it.
    GC.gc()

    # Write the scaled data to the output file
    open(output_file, "w") do f
        return SDDP.JSON.print(f, scaled_data)
    end

    return scaled_data
end

"""
    should_write_ex_post_quantity_bid_output_file(inputs::Inputs, run_time_options::RunTimeOptions)

Check if the ex-post quantity bid output file should be written.
"""
function should_write_ex_post_quantity_bid_output_file(
    inputs::Inputs,
    run_time_options::RunTimeOptions,
)
    # Write the ex-post quantity bid output file only if the procedure is ex-post commercial, if it is
    # skipped, write in the ex-post physical procedure.
    return (is_ex_post_problem(run_time_options) && is_physical_problem(run_time_options)) &&
           construction_type_ex_post_commercial(inputs) == Configurations_ConstructionType.SKIP ||
           (is_ex_post_problem(run_time_options) && is_commercial_problem(run_time_options))
end
