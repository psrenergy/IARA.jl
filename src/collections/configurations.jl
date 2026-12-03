#  Copyright (c) 2024: PSR, CCEE (Câmara de Comercialização de Energia  
#      Elétrica), and contributors
#  This Source Code Form is subject to the terms of the Mozilla Public
#  License, v. 2.0. If a copy of the MPL was not distributed with this
#  file, You can obtain one at https://mozilla.org/MPL/2.0/.
#############################################################################
# IARA
# See https://github.com/psrenergy/IARA.jl
#############################################################################

# ---------------------------------------------------------------------
# Collection definition
# ---------------------------------------------------------------------
"""
    Configurations

Configurations for the problem.
"""
@kwdef mutable struct Configurations <: AbstractCollection
    path_case::String = ""
    language::String = "en"
    number_of_periods::Int = 0
    number_of_scenarios::Int = 0
    number_of_subperiods::Int = 0
    number_of_nodes::Optional{Int} = nothing
    number_of_subscenarios::Int = 0
    train_mincost_iteration_limit::Optional{Int} = nothing
    train_mincost_time_limit_sec::Optional{Float64} = nothing
    train_mincost_forward_pass_max_depth::Int = 0
    initial_date_time::DateTime = DateTime(1)
    time_series_step::Configurations_TimeSeriesStep.T = Configurations_TimeSeriesStep.ONE_MONTH_PER_PERIOD
    subperiod_duration_in_hours::Vector{Float64} = []
    policy_graph_type::Configurations_PolicyGraphType.T = Configurations_PolicyGraphType.LINEAR
    expected_number_of_repeats_per_node::Vector{Float64} = []
    intra_period_chronological_constraints::Configurations_IntraPeriodChronologicalConstraints.T =
        Configurations_IntraPeriodChronologicalConstraints.CYCLIC
    cycle_discount_rate::Float64 = 0.0
    cycle_duration_in_hours::Float64 = 0.0
    max_iteration_nash_equilibrium::Int = 0
    parp_max_lags::Optional{Int} = nothing
    renewable_scenarios_files::Configurations_UncertaintyScenariosFiles.T =
        Configurations_UncertaintyScenariosFiles.EX_ANTE_AND_EX_POST
    inflow_model::Configurations_InflowModel.T =
        Configurations_InflowModel.READ_INFLOW_FROM_FILE
    inflow_scenarios_files::Configurations_UncertaintyScenariosFiles.T =
        Configurations_UncertaintyScenariosFiles.EX_ANTE_AND_EX_POST
    demand_scenarios_files::Configurations_UncertaintyScenariosFiles.T =
        Configurations_UncertaintyScenariosFiles.EX_ANTE_AND_EX_POST
    bid_price_validation::Configurations_BidPriceValidation.T =
        Configurations_BidPriceValidation.DO_NOT_VALIDATE
    bid_processing::Configurations_BidProcessing.T =
        Configurations_BidProcessing.READ_BIDS_FROM_FILE
    max_rev_equilibrium_bus_aggregation_type::Configurations_MaxRevEquilibriumBusAggregationType.T =
        Configurations_MaxRevEquilibriumBusAggregationType.DO_NOT_AGGREGATE
    max_rev_equilibrium_bid_initialization::Configurations_MaxRevEquilibriumBidInitialization.T =
        Configurations_MaxRevEquilibriumBidInitialization.READ_BIDS_FROM_FILE
    construction_type_ex_ante_physical::Configurations_ConstructionType.T =
        Configurations_ConstructionType.SKIP
    construction_type_ex_ante_commercial::Configurations_ConstructionType.T =
        Configurations_ConstructionType.SKIP
    construction_type_ex_post_physical::Configurations_ConstructionType.T =
        Configurations_ConstructionType.SKIP
    construction_type_ex_post_commercial::Configurations_ConstructionType.T =
        Configurations_ConstructionType.SKIP
    integer_variable_representation_mincost::Configurations_IntegerVariableRepresentation.T =
        Configurations_IntegerVariableRepresentation.CALCULATE_NORMALLY
    integer_variable_representation_ex_ante_physical::Configurations_IntegerVariableRepresentation.T =
        Configurations_IntegerVariableRepresentation.CALCULATE_NORMALLY
    integer_variable_representation_ex_ante_commercial::Configurations_IntegerVariableRepresentation.T =
        Configurations_IntegerVariableRepresentation.CALCULATE_NORMALLY
    integer_variable_representation_ex_post_physical::Configurations_IntegerVariableRepresentation.T =
        Configurations_IntegerVariableRepresentation.CALCULATE_NORMALLY
    integer_variable_representation_ex_post_commercial::Configurations_IntegerVariableRepresentation.T =
        Configurations_IntegerVariableRepresentation.CALCULATE_NORMALLY
    network_representation_mincost::Configurations_NetworkRepresentation.T =
        Configurations_NetworkRepresentation.NODAL
    network_representation_ex_ante_physical::Configurations_NetworkRepresentation.T =
        Configurations_NetworkRepresentation.NODAL
    network_representation_ex_ante_commercial::Configurations_NetworkRepresentation.T =
        Configurations_NetworkRepresentation.NODAL
    network_representation_ex_post_physical::Configurations_NetworkRepresentation.T =
        Configurations_NetworkRepresentation.NODAL
    network_representation_ex_post_commercial::Configurations_NetworkRepresentation.T =
        Configurations_NetworkRepresentation.NODAL
    settlement_type::Configurations_FinancialSettlementType.T = Configurations_FinancialSettlementType.EX_ANTE
    hour_subperiod_map_file::Optional{String} = nothing
    fcf_cuts_file::Optional{String} = nothing
    period_season_map_file::Optional{String} = nothing
    spot_price_floor::Optional{Float64} = nothing
    spot_price_cap::Optional{Float64} = nothing
    virtual_reservoir_correspondence_type::Configurations_VirtualReservoirCorrespondenceType.T =
        Configurations_VirtualReservoirCorrespondenceType.STANDARD_CORRESPONDENCE_CONSTRAINT
    virtual_reservoir_residual_revenue_split_type::Configurations_VirtualReservoirResidualRevenueSplitType.T =
        Configurations_VirtualReservoirResidualRevenueSplitType.BY_INFLOW_SHARES
    bid_price_limit_markup_non_justified_profile::Float64 = 0.0
    bid_price_limit_markup_justified_profile::Float64 = 0.0
    bid_price_limit_markup_non_justified_independent::Float64 = 0.0
    bid_price_limit_markup_justified_independent::Float64 = 0.0
    bid_price_limit_low_reference::Optional{Float64} = nothing
    bid_price_limit_high_reference::Float64 = 0.0
    reference_curve_number_of_segments::Int = 0
    reference_curve_multipliers::Vector{Float64} = []
    reference_curve_final_segment_price_markup::Float64 = 0.0
    supply_function_equilibrium_min_slope::Float64 = 0.0
    supply_function_equilibrium_max_slope::Float64 = 0.0
    supply_function_equilibrium_max_iterations::Int = 0
    supply_function_equilibrium_max_cost_multiplier::Float64 = 0.0
    supply_function_equilibrium_force_origin_on_output::Configurations_SupplyFunctionEquilibriumForcedShift.T =
        Configurations_SupplyFunctionEquilibriumForcedShift.DO_NOT_FORCE
    supply_function_equilibrium_max_curve_points::Int = 0
    market_clearing_read_cuts_once_in_cyclic_graph::Bool = false
    market_clearing_clear_solver_data::Bool = false

    # CVaR risk measure
    cvar_alpha::Float64 = 0.0
    cvar_lambda::Float64 = 0.0

    # Penalty costs
    demand_deficit_cost::Float64 = 0.0
    market_clearing_tiebreaker_weight_for_om_costs::Float64 = 0.0
    market_clearing_tiebreaker_weight_for_fcf::Float64 = 0.0

    # Caches
    period_season_map = Array{Float64, 3}(undef, 3, 0, 0)
    plot_strings_dict::Dict{String, String} = Dict()
end

# ---------------------------------------------------------------------
# Collection manipulation
# ---------------------------------------------------------------------

"""
    initialize!(configurations::Configurations, inputs::AbstractInputs)

Initialize the Configurations collection from the database.
"""
function initialize!(configurations::Configurations, inputs::AbstractInputs)
    configurations.path_case = path_case(inputs.db)
    configurations.language = Quiver.read_scalar_strings(inputs.db, "Configuration", "language")[1]
    configurations.train_mincost_time_limit_sec =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "train_mincost_time_limit_sec")[1]
    configurations.number_of_periods =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "number_of_periods")[1]
    configurations.number_of_scenarios =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "number_of_scenarios")[1]
    configurations.number_of_subperiods =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "number_of_subperiods")[1]
    configurations.number_of_nodes =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "number_of_nodes")[1]
    configurations.number_of_subscenarios =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "number_of_subscenarios")[1]
    configurations.train_mincost_iteration_limit =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "train_mincost_iteration_limit")[1]
    configurations.train_mincost_forward_pass_max_depth =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "train_mincost_forward_pass_max_depth")[1]
    configurations.initial_date_time = DateTime(
        Quiver.read_scalar_strings(inputs.db, "Configuration", "initial_date_time")[1],
        "yyyy-mm-ddTHH:MM:SS",
    )
    configurations.time_series_step =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "time_series_step")[1],
            Configurations_TimeSeriesStep.T,
        )
    configurations.policy_graph_type =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "policy_graph_type")[1],
            Configurations_PolicyGraphType.T,
        )
    configurations.intra_period_chronological_constraints =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "intra_period_chronological_constraints")[1],
            Configurations_IntraPeriodChronologicalConstraints.T,
        )
    max_iteration_nash_equilibrium =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "max_iteration_nash_equilibrium")[1]
    configurations.max_iteration_nash_equilibrium = max_iteration_nash_equilibrium
    configurations.renewable_scenarios_files =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "renewable_scenarios_files")[1],
            Configurations_UncertaintyScenariosFiles.T,
        )
    configurations.inflow_model =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "inflow_model")[1],
            Configurations_InflowModel.T,
        )
    configurations.inflow_scenarios_files =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "inflow_scenarios_files")[1],
            Configurations_UncertaintyScenariosFiles.T,
        )
    configurations.demand_scenarios_files =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "demand_scenarios_files")[1],
            Configurations_UncertaintyScenariosFiles.T,
        )
    configurations.bid_price_validation =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "bid_price_validation")[1],
            Configurations_BidPriceValidation.T,
        )
    configurations.bid_processing =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "bid_processing")[1],
            Configurations_BidProcessing.T,
        )
    configurations.max_rev_equilibrium_bus_aggregation_type =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "max_rev_equilibrium_bus_aggregation_type")[1],
            Configurations_MaxRevEquilibriumBusAggregationType.T,
        )
    configurations.max_rev_equilibrium_bid_initialization =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "max_rev_equilibrium_bid_initialization")[1],
            Configurations_MaxRevEquilibriumBidInitialization.T,
        )
    configurations.settlement_type =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "settlement_type")[1],
            Configurations_FinancialSettlementType.T,
        )
    configurations.cycle_discount_rate =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "cycle_discount_rate")[1]
    configurations.cycle_duration_in_hours =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "cycle_duration_in_hours")[1]
    configurations.parp_max_lags =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "parp_max_lags")[1]
    configurations.demand_deficit_cost =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "demand_deficit_cost")[1]
    configurations.market_clearing_tiebreaker_weight_for_om_costs =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "market_clearing_tiebreaker_weight_for_om_costs")[1]
    configurations.market_clearing_tiebreaker_weight_for_fcf =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "market_clearing_tiebreaker_weight_for_fcf")[1]
    configurations.construction_type_ex_ante_physical =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "construction_type_ex_ante_physical")[1],
            Configurations_ConstructionType.T,
        )
    configurations.construction_type_ex_ante_commercial =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "construction_type_ex_ante_commercial")[1],
            Configurations_ConstructionType.T,
        )
    configurations.construction_type_ex_post_physical =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "construction_type_ex_post_physical")[1],
            Configurations_ConstructionType.T,
        )
    configurations.construction_type_ex_post_commercial =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "construction_type_ex_post_commercial")[1],
            Configurations_ConstructionType.T,
        )
    configurations.integer_variable_representation_ex_ante_physical =
        convert_to_enum(
            Quiver.read_scalar_integers(
                inputs.db,
                "Configuration",
                "integer_variable_representation_ex_ante_physical",
            )[1],
            Configurations_IntegerVariableRepresentation.T,
        )
    configurations.integer_variable_representation_ex_ante_commercial =
        convert_to_enum(
            Quiver.read_scalar_integers(
                inputs.db,
                "Configuration",
                "integer_variable_representation_ex_ante_commercial",
            )[1],
            Configurations_IntegerVariableRepresentation.T,
        )
    configurations.integer_variable_representation_ex_post_physical =
        convert_to_enum(
            Quiver.read_scalar_integers(
                inputs.db,
                "Configuration",
                "integer_variable_representation_ex_post_physical",
            )[1],
            Configurations_IntegerVariableRepresentation.T,
        )
    configurations.integer_variable_representation_ex_post_commercial =
        convert_to_enum(
            Quiver.read_scalar_integers(
                inputs.db,
                "Configuration",
                "integer_variable_representation_ex_post_commercial",
            )[1],
            Configurations_IntegerVariableRepresentation.T,
        )
    configurations.network_representation_mincost =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "network_representation_mincost")[1],
            Configurations_NetworkRepresentation.T,
        )
    configurations.network_representation_ex_ante_physical =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "network_representation_ex_ante_physical")[1],
            Configurations_NetworkRepresentation.T,
        )
    configurations.network_representation_ex_ante_commercial =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "network_representation_ex_ante_commercial")[1],
            Configurations_NetworkRepresentation.T,
        )
    configurations.network_representation_ex_post_physical =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "network_representation_ex_post_physical")[1],
            Configurations_NetworkRepresentation.T,
        )
    configurations.network_representation_ex_post_commercial =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "network_representation_ex_post_commercial")[1],
            Configurations_NetworkRepresentation.T,
        )
    configurations.spot_price_floor = Quiver.read_scalar_floats(inputs.db, "Configuration", "spot_price_floor")[1]
    configurations.spot_price_cap = Quiver.read_scalar_floats(inputs.db, "Configuration", "spot_price_cap")[1]
    configurations.virtual_reservoir_correspondence_type =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "virtual_reservoir_correspondence_type")[1],
            Configurations_VirtualReservoirCorrespondenceType.T,
        )
    configurations.virtual_reservoir_residual_revenue_split_type =
        convert_to_enum(
            Quiver.read_scalar_integers(inputs.db, "Configuration", "virtual_reservoir_residual_revenue_split_type")[1],
            Configurations_VirtualReservoirResidualRevenueSplitType.T,
        )
    configurations.bid_price_limit_markup_non_justified_profile =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "bid_price_limit_markup_non_justified_profile")[1]
    configurations.bid_price_limit_markup_justified_profile =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "bid_price_limit_markup_justified_profile")[1]
    configurations.bid_price_limit_markup_non_justified_independent =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "bid_price_limit_markup_non_justified_independent")[1]
    configurations.bid_price_limit_markup_justified_independent =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "bid_price_limit_markup_justified_independent")[1]
    configurations.bid_price_limit_low_reference =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "bid_price_limit_low_reference")[1]
    configurations.bid_price_limit_high_reference =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "bid_price_limit_high_reference")[1]
    configurations.reference_curve_number_of_segments =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "reference_curve_number_of_segments")[1]
    configurations.reference_curve_final_segment_price_markup =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "reference_curve_final_segment_price_markup")[1]
    configurations.supply_function_equilibrium_min_slope =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "supply_function_equilibrium_min_slope")[1]
    configurations.supply_function_equilibrium_max_slope =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "supply_function_equilibrium_max_slope")[1]
    configurations.supply_function_equilibrium_max_iterations =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "supply_function_equilibrium_max_iterations")[1]
    configurations.supply_function_equilibrium_max_cost_multiplier =
        Quiver.read_scalar_floats(inputs.db, "Configuration", "supply_function_equilibrium_max_cost_multiplier")[1]
    configurations.supply_function_equilibrium_force_origin_on_output =
        convert_to_enum(
            Quiver.read_scalar_integers(
                inputs.db,
                "Configuration",
                "supply_function_equilibrium_force_origin_on_output",
            )[1],
            Configurations_SupplyFunctionEquilibriumForcedShift.T,
        )
    configurations.supply_function_equilibrium_max_curve_points =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "supply_function_equilibrium_max_curve_points")[1]
    configurations.market_clearing_read_cuts_once_in_cyclic_graph =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "market_clearing_read_cuts_once_in_cyclic_graph")[1] |>
        Bool
    configurations.market_clearing_clear_solver_data =
        Quiver.read_scalar_integers(inputs.db, "Configuration", "market_clearing_clear_solver_data")[1] |> Bool
    configurations.cvar_alpha = Quiver.read_scalar_floats(inputs.db, "Configuration", "cvar_alpha")[1]
    configurations.cvar_lambda = Quiver.read_scalar_floats(inputs.db, "Configuration", "cvar_lambda")[1]

    # Load vectors
    configurations.subperiod_duration_in_hours =
        Quiver.read_vector_floats(inputs.db, "Configuration", "subperiod_duration_in_hours")[1]
    configurations.expected_number_of_repeats_per_node =
        Quiver.read_vector_floats(inputs.db, "Configuration", "expected_number_of_repeats_per_node")[1]
    configurations.reference_curve_multipliers =
        Quiver.read_vector_floats(inputs.db, "Configuration", "reference_curve_multipliers")[1]

    # Load time series files
    time_series_files = Quiver.read_time_series_files(inputs.db, "Configuration")
    configurations.hour_subperiod_map_file = time_series_files["hour_subperiod_map"]
    configurations.fcf_cuts_file = time_series_files["fcf_cuts"]
    configurations.period_season_map_file = time_series_files["period_season_map"]

    configurations.period_season_map =
        ones(Int, 3, configurations.number_of_scenarios, configurations.number_of_periods)

    update_time_series_from_db!(configurations, inputs.db, initial_date_time(inputs))

    return nothing
end

"""
    update_configuration!(db::Quiver.Database; kwargs...)

Update the Configuration table in the database.

Example:
```julia
IARA.update_configuration!(
    db;
    number_of_scenarios = 12,
)
```
"""
function update_configuration!(db::Quiver.Database; kwargs...)
    label = Quiver.read_scalar_strings(db, "Configuration", "label")[1]
    sql_typed_kwargs = build_sql_typed_kwargs(kwargs)
    Quiver.update_element_by_label!(db, "Configuration", label; sql_typed_kwargs...)
    return db
end

function update_time_series_from_db!(
    configurations::Configurations,
    db::Quiver.Database,
    period_date_time::DateTime,
)
    return nothing
end

"""
    validate(configurations::Configurations)

Validate the Configurations' parameters. Return the number of errors found.
"""
function validate(configurations::Configurations)
    num_errors = 0
    if !(configurations.language in ["en", "pt"])
        @error("Language must be either \"en\" or \"pt\".")
        num_errors += 1
    end
    # An absent time limit means "no limit", so only a stored value can be invalid.
    if !isnothing(configurations.train_mincost_time_limit_sec) &&
       configurations.train_mincost_time_limit_sec < 0
        @error("train_mincost_time_limit_sec must be non-negative.")
        num_errors += 1
    end
    if configurations.train_mincost_forward_pass_max_depth < 0
        @error("train_mincost_forward_pass_max_depth must be non-negative.")
        num_errors += 1
    end
    if configurations.supply_function_equilibrium_max_curve_points < 0
        @error("supply_function_equilibrium_max_curve_points must be non-negative.")
        num_errors += 1
    end
    if configurations.number_of_periods <= 0
        @error("Number of periods must be positive.")
        num_errors += 1
    end
    if configurations.number_of_scenarios <= 0
        @error("Number of scenarios must be positive.")
        num_errors += 1
    end
    if configurations.number_of_subperiods <= 0
        @error("Number of subperiods must be positive.")
        num_errors += 1
    end
    if configurations.policy_graph_type == Configurations_PolicyGraphType.CYCLIC_WITH_NULL_ROOT
        if isnothing(configurations.number_of_nodes)
            @error("Configuration parameter number_of_nodes must be defined when using a cyclic policy graph for SDDP.")
            num_errors += 1
        elseif configurations.number_of_nodes <= 0
            @error(
                "Configuration parameter number_of_nodes must be positive. Current value is $(configurations.number_of_nodes)."
            )
            num_errors += 1
        else # valid number_of_nodes
            if length(configurations.expected_number_of_repeats_per_node) != 0 &&
               length(configurations.expected_number_of_repeats_per_node) != configurations.number_of_nodes
                @error(
                    "Expected number of repeats per node must either be empty or have the same length as the number of nodes."
                )
                num_errors += 1
            end
        end
    end
    if !isempty(configurations.reference_curve_multipliers)
        if !all(0.0 .< configurations.reference_curve_multipliers .<= 1.0)
            @error("Reference curve multipliers must all lie in the interval (0, 1].")
            num_errors += 1
        elseif !issorted(configurations.reference_curve_multipliers; lt = <=)
            @error("Reference curve multipliers must be strictly increasing.")
            num_errors += 1
        elseif last(configurations.reference_curve_multipliers) != 1.0
            # Not an error: the energy above the last multiplier is offered as a final segment
            # priced with the reference_curve_final_segment_price_markup.
            @warn(
                "The last reference curve multiplier is $(last(configurations.reference_curve_multipliers)), not 1.0. " *
                "The remaining energy will be offered in a single segment priced with the final segment markup."
            )
        end
    end
    if configurations.max_iteration_nash_equilibrium < 0
        @error("Maximum number of iterations for Nash equilibrium must be non-negative.")
        num_errors += 1
    end
    # Check if Nash equilibrium is enabled (bid_processing == 3 means MAX_REVENUE_ITERATED_BIDS)
    if configurations.max_iteration_nash_equilibrium == 0 &&
       configurations.bid_processing == Configurations_BidProcessing.ITERATED_BIDS_FROM_MAXIMIZE_REVENUE_EQUILIBRIUM
        @error(
            "Maximum number of iterations for Nash equilibrium must be greater than zero if Nash equilibrium is to be calculated."
        )
        num_errors += 1
    end
    if length(configurations.subperiod_duration_in_hours) != configurations.number_of_subperiods
        @error("Subperiod duration in hours must have the same length as the number of subperiods.")
        num_errors += 1
    end
    if configurations.demand_deficit_cost < 0
        @error("Demand Unit deficit cost must be non-negative.")
        num_errors += 1
    end
    if configurations.market_clearing_tiebreaker_weight_for_om_costs < 0
        @error(
            "Market clearing tiebreaker weight cannot be less than zero. Current value: $(configurations.market_clearing_tiebreaker_weight_for_om_costs)"
        )
        num_errors += 1
    end
    if configurations.market_clearing_tiebreaker_weight_for_fcf < 0
        @error(
            "Market clearing tiebreaker weight cannot be less than zero. Current value: $(configurations.market_clearing_tiebreaker_weight_for_fcf)"
        )
        num_errors += 1
    end
    if configurations.policy_graph_type == Configurations_PolicyGraphType.CYCLIC_WITH_NULL_ROOT &&
       configurations.cycle_discount_rate == 0
        @error(
            "If the policy graph is not linear, the cycle discount rate must be positive. Current discount rate: $(configurations.cycle_discount_rate)"
        )
        num_errors += 1
    end
    # Check if inflow_model requires PAR(p) parameters
    inflow_parp_options = [
        Configurations_InflowModel.FIT_PARP_MODEL_FROM_DATA,
        Configurations_InflowModel.READ_PARP_COEFFICIENTS,
    ]
    if configurations.inflow_model in inflow_parp_options && isnothing(configurations.parp_max_lags)
        @error("Inflow is set to use the PAR(p) model, but the maximum number of lags is undefined.")
        num_errors += 1
    end
    if configurations.integer_variable_representation_ex_ante_physical ==
       Configurations_IntegerVariableRepresentation.FROM_EX_ANTE_PHYSICAL
        @error(
            "Ex-ante physical clearing model cannot have fixed integer variables from previous step, because it is the first step."
        )
        num_errors += 1
    end
    if !isnothing(configurations.spot_price_floor) && configurations.spot_price_floor < 0
        @error("Spot price floor must be non-negative.")
        num_errors += 1
    end
    if !isnothing(configurations.spot_price_cap) && configurations.spot_price_cap < 0
        @error("Spot price cap must be non-negative.")
        num_errors += 1
    end
    if !isnothing(configurations.spot_price_cap) && !isnothing(configurations.spot_price_floor) &&
       configurations.spot_price_cap <= configurations.spot_price_floor
        @error("Spot price cap must be greater than the spot price floor.")
        num_errors += 1
    end
    if configurations.integer_variable_representation_mincost ==
       Configurations_IntegerVariableRepresentation.FROM_EX_ANTE_PHYSICAL
        @error(
            "Mincost model cannot have FROM_EX_ANTE_PHYSICAL integer variables, because it is not a clearing problem."
        )
        num_errors += 1
    end
    # Check if bid price validation is enabled (bid_price_validation != DO_NOT_VALIDATE)
    if configurations.bid_price_validation != Configurations_BidPriceValidation.DO_NOT_VALIDATE
        if isnothing(configurations.bid_price_limit_low_reference)
            @error("Bid price limit low reference must be defined when bidding group bid validation is enabled.")
            num_errors += 1
        end
    end
    if configurations.supply_function_equilibrium_min_slope < DEFAULT_TOLERANCE
        @error(
            "supply_function_equilibrium_min_slope must be at least $(DEFAULT_TOLERANCE). " *
            "Current value: $(configurations.supply_function_equilibrium_min_slope)."
        )
        num_errors += 1
    end
    if configurations.supply_function_equilibrium_max_slope <= configurations.supply_function_equilibrium_min_slope
        @error(
            "supply_function_equilibrium_max_slope must be greater than supply_function_equilibrium_min_slope. " *
            "Current values: max_slope = $(configurations.supply_function_equilibrium_max_slope), min_slope = $(configurations.supply_function_equilibrium_min_slope)."
        )
        num_errors += 1
    end
    if configurations.cvar_alpha <= 0.0 || configurations.cvar_alpha > 1.0
        @error("cvar_alpha must be in (0.0, 1.0].")
        num_errors += 1
    end
    if configurations.cvar_lambda < 0.0 || configurations.cvar_lambda > 1.0
        @error("cvar_lambda must be in [0.0, 1.0].")
        num_errors += 1
    end
    return num_errors
end

"""
    advanced_validations(inputs::AbstractInputs, configurations::Configurations)

Validate the Configurations' context within the inputs. Return the number of errors found.
"""
function advanced_validations(inputs::AbstractInputs, configurations::Configurations)
    num_errors = 0

    if is_market_clearing(inputs)
        model_type_warning = false
        if use_virtual_reservoirs(inputs)
            if market_clearing_tiebreaker_weight_for_fcf(inputs) > 0.0 && !has_fcf_cuts_to_read(inputs)
                @error(
                    "When using virtual reservoirs and a non-zero market clearing tiebreaker weight for FCF, the FCF cuts file must be provided. If no FCF data is available, set the tiebreaker weight to zero."
                )
            end
            if (
                configurations.construction_type_ex_ante_physical != Configurations_ConstructionType.HYBRID &&
                configurations.construction_type_ex_ante_physical != Configurations_ConstructionType.SKIP
            )
                model_type_warning = true
                configurations.construction_type_ex_ante_physical = Configurations_ConstructionType.HYBRID
            end
            if (
                configurations.construction_type_ex_ante_commercial != Configurations_ConstructionType.HYBRID &&
                configurations.construction_type_ex_ante_commercial != Configurations_ConstructionType.SKIP
            )
                model_type_warning = true
                configurations.construction_type_ex_ante_commercial = Configurations_ConstructionType.HYBRID
            end
            if configurations.construction_type_ex_post_physical == Configurations_ConstructionType.SKIP
                @error("Ex-post physical clearing model cannot be skipped when using virtual reservoirs.")
                num_errors += 1
            elseif configurations.construction_type_ex_ante_physical != Configurations_ConstructionType.HYBRID
                model_type_warning = true
                configurations.construction_type_ex_post_physical = Configurations_ConstructionType.HYBRID
            end
            if (
                configurations.construction_type_ex_post_commercial != Configurations_ConstructionType.HYBRID &&
                configurations.construction_type_ex_post_commercial != Configurations_ConstructionType.SKIP
            )
                model_type_warning = true
                configurations.construction_type_ex_post_commercial = Configurations_ConstructionType.HYBRID
            end
            if model_type_warning
                @warn("All clearing models must be hybrid or skipped when using virtual reservoirs.")
            end
        else
            if market_clearing_tiebreaker_weight_for_fcf(inputs) > 0.0
                @warn(
                    "Market clearing tiebreaker weight for FCF is greater than zero, but virtual reservoirs clearing representation is not being used. FCF data will not be considered, and the tiebreaker weight will have no effect."
                )
            end
        end
        if settlement_type(inputs) == Configurations_FinancialSettlementType.NONE
            @warn("Settlement type is NONE. No revenue will be calculated.")
        else
            if configurations.construction_type_ex_post_physical == Configurations_ConstructionType.SKIP &&
               configurations.construction_type_ex_post_commercial == Configurations_ConstructionType.SKIP
                @error(
                    "When using a settlement type, either ex-post physical or ex-post commercial clearing must occur — both cannot be skipped."
                )
                num_errors += 1
            end
            if settlement_type(inputs) in
               [Configurations_FinancialSettlementType.TWO_SETTLEMENT, Configurations_FinancialSettlementType.EX_ANTE]
                if configurations.construction_type_ex_ante_physical == Configurations_ConstructionType.SKIP &&
                   configurations.construction_type_ex_ante_commercial == Configurations_ConstructionType.SKIP
                    @error(
                        "When using settlement type $(settlement_type(inputs)), either ex-ante physical or ex-ante commercial clearing must occur — both cannot be skipped."
                    )
                    num_errors += 1
                end
            end
            if configurations.construction_type_ex_ante_physical == Configurations_ConstructionType.SKIP &&
               settlement_type(inputs) == Configurations_FinancialSettlementType.TWO_SETTLEMENT
                @warn(
                    "The ex-ante physical clearing model is skipped. " *
                    "Instead, generation data for revenue calculation will be sourced from the ex-ante commercial clearing model. " *
                    "This represents a non-standard execution type."
                )
            end
            if configurations.construction_type_ex_post_physical == Configurations_ConstructionType.SKIP
                @warn(
                    "The ex-post physical clearing model is skipped. " *
                    "Instead, generation data for revenue calculation will be sourced from the ex-post commercial clearing model. " *
                    "This represents a non-standard execution type."
                )
            end
        end
    end
    if is_market_clearing(inputs) || run_mode(inputs) == RunMode.SINGLE_PERIOD_HEURISTIC_BID ||
       run_mode(inputs) == RunMode.INTERFACE_CALL
        if configurations.number_of_subscenarios <= 0
            @error("Number of subscenarios must be positive.")
            num_errors += 1
        end
    end
    if use_virtual_reservoirs(inputs)
        if !any_elements(inputs, VirtualReservoir)
            @error("Virtual reservoirs must be defined when using the virtual reservoirs clearing representation.")
            num_errors += 1
        end
        if is_market_clearing(inputs) && generate_heuristic_bids_for_clearing(inputs)
            if !has_fcf_cuts_to_read(inputs)
                @error(
                    "FCF cuts file is not defined. Generating heuristic bids for virtual reservoirs requires FCF cuts to be read."
                )
                num_errors += 1
            end
        end
    end

    # Validate if the cycle_duration_in_years matches other time parameters
    if cyclic_policy_graph(inputs)
        subproblem_duration = sum(subperiod_duration_in_hours(inputs, subperiod) for subperiod in subperiods(inputs))
        calculated_cycle_duration =
            subproblem_duration * sum(expected_number_of_repeats_per_node(inputs, node) for node in nodes(inputs))
        if configurations.cycle_duration_in_hours != calculated_cycle_duration
            @warn(
                """
            Cycle duration in hours is $(configurations.cycle_duration_in_hours). This parameter is used to determine the node discount rate from the cycle discount rate. 
            Actual cycle duration is calculated considering the subproblem duration, number of nodes, and expected number of repeats per node. Its value is $calculated_cycle_duration."""
            )
        end
    end

    return num_errors
end

function iara_log_configurations(inputs::AbstractInputs)
    @info("   periods: $(number_of_periods(inputs))")
    @info("   scenarios: $(number_of_scenarios(inputs))")
    @info("   subperiods: $(number_of_subperiods(inputs))")
    if is_market_clearing(inputs)
        @info("   subscenarios: $(inputs.collections.configurations.number_of_subscenarios)")
    end
    @info("")

    if is_market_clearing(inputs)
        @info("Market Clearing Subproblems:")
        @info("")
        @info(
            Printf.@sprintf " %-20s %-20s %-20s %-20s" "Subproblem" "Execution Mode" "Integer Variables" "Network Representation"
        )
        for clearing_model_subproblem in instances(RunTime_ClearingSubproblem.T)
            run_time_options = RunTimeOptions(; clearing_model_subproblem = clearing_model_subproblem)
            iara_log(inputs, run_time_options)
        end
    elseif is_mincost(inputs)
        run_time_options = RunTimeOptions()
        _integer_variable_representation = integer_variable_representation(inputs, run_time_options)
        _network_representation = network_representation(inputs, run_time_options)
        @info("Min cost Subproblems:")
        @info("   Integer variables: $(enum_name_to_string(_integer_variable_representation))")
        @info("   Network representation: $(enum_name_to_string(_network_representation))")
    end

    return nothing
end

# ---------------------------------------------------------------------
# Collection getters
# ---------------------------------------------------------------------

"""
    path_case(inputs::AbstractInputs)

Return the path to the case.
"""
path_case(inputs::AbstractInputs) = inputs.collections.configurations.path_case

"""
    debug_path(inputs::AbstractInputs)

Return the debug path for the case.
"""
debug_path(inputs::AbstractInputs) = joinpath(path_case(inputs), "debug")

"""
    language(inputs::AbstractInputs)

Return the language of the case.
"""
language(inputs::AbstractInputs) = inputs.collections.configurations.language

"""
    train_mincost_time_limit_sec(inputs::AbstractInputs)
Return the time limit for the case.
"""
function train_mincost_time_limit_sec(inputs::AbstractInputs)
    # Both an absent value and a stored zero mean "no time limit".
    if isnothing(inputs.collections.configurations.train_mincost_time_limit_sec) ||
       inputs.collections.configurations.train_mincost_time_limit_sec == 0
        return nothing
    else
        return inputs.collections.configurations.train_mincost_time_limit_sec
    end
end

"""
    path_parp(inputs::AbstractInputs)

Return the path to the PAR(p) model files.
"""
path_parp(inputs::AbstractInputs) = joinpath(path_case(inputs), "parp")
path_parp(db::Quiver.Database) = joinpath(path_case(db), "parp")

"""
    number_of_periods(inputs::AbstractInputs)

Return the number of periods in the problem.
"""
number_of_periods(inputs::AbstractInputs) = inputs.collections.configurations.number_of_periods
"""
    periods(inputs::AbstractInputs)

Return all problem periods.
"""
periods(inputs::AbstractInputs) = collect(1:number_of_periods(inputs))

"""
    number_of_scenarios(inputs::AbstractInputs)

Return the number of scenarios in the problem.
"""
number_of_scenarios(inputs::AbstractInputs) = inputs.collections.configurations.number_of_scenarios

"""
    scenarios(inputs::AbstractInputs)

Return all problem scenarios.
"""
scenarios(inputs::AbstractInputs) = collect(1:number_of_scenarios(inputs))

"""
    number_of_subperiods(inputs::AbstractInputs)

Return the number of subperiods in the problem.
"""
number_of_subperiods(inputs::AbstractInputs) = inputs.collections.configurations.number_of_subperiods

"""
    subperiods(inputs::AbstractInputs)

Return all problem subperiods.
"""
subperiods(inputs::AbstractInputs) = collect(1:number_of_subperiods(inputs))

"""
    number_of_nodes(inputs::AbstractInputs)

Return the number of nodes in the SDDP policy graph.
"""
number_of_nodes(inputs::AbstractInputs) = inputs.collections.configurations.number_of_nodes

"""
    nodes(inputs::AbstractInputs)

Return all nodes in the SDDP policy graph, except for the root node.
"""
nodes(inputs::AbstractInputs) = collect(1:number_of_nodes(inputs))

"""
    number_of_subscenarios(inputs::AbstractInputs, run_time_options)

Return the number of subscenarios to simulate.
"""
function number_of_subscenarios(inputs::AbstractInputs, run_time_options)
    if is_ex_post_problem(run_time_options) || run_time_options.force_all_subscenarios
        return inputs.collections.configurations.number_of_subscenarios
    else
        return 1
    end
end

"""
    subscenarios(inputs::AbstractInputs, run_time_options)

Return all subscenarios to simulate.
"""
subscenarios(inputs::AbstractInputs, run_time_options) = collect(1:number_of_subscenarios(inputs, run_time_options))

"""
    train_mincost_iteration_limit(inputs::AbstractInputs)

Return the iteration limit.
"""
function train_mincost_iteration_limit(inputs::AbstractInputs)
    return inputs.collections.configurations.train_mincost_iteration_limit
end

"""
    cvar_alpha(inputs::AbstractInputs)

Return the CVaR confidence level α.
"""
cvar_alpha(inputs::AbstractInputs) = inputs.collections.configurations.cvar_alpha

"""
    cvar_lambda(inputs::AbstractInputs)

Return the weight on Expectation in the convex combination with CVaR.
When 0.0, the formulation is risk-neutral.
"""
cvar_lambda(inputs::AbstractInputs) = inputs.collections.configurations.cvar_lambda

"""
    initial_date_time(inputs::AbstractInputs)

Return the initial date of the problem.
"""
initial_date_time(inputs::AbstractInputs) = inputs.collections.configurations.initial_date_time

"""
    time_series_step(inputs::AbstractInputs)

Return the Time series step.
"""
time_series_step(inputs::AbstractInputs) = inputs.collections.configurations.time_series_step

"""
    periods_per_year(inputs::AbstractInputs)

Return the number of periods per year.
"""
function periods_per_year(inputs::AbstractInputs)
    if time_series_step(inputs) == Configurations_TimeSeriesStep.ONE_MONTH_PER_PERIOD
        return 12
    elseif time_series_step(inputs) == Configurations_TimeSeriesStep.FROZEN_TIME
        if cyclic_policy_graph(inputs)
            return number_of_nodes(inputs)
        else
            error("Periods per year is undefined for linear policy graphs with frozen time step.")
        end
    else
        error("Time series step $(time_series_step(inputs)) not implemented.")
    end
end

"""
    subperiod_duration_in_hours(inputs::AbstractInputs)

Return the subperiod duration in hours for all subperiods.
"""
subperiod_duration_in_hours(inputs::AbstractInputs) = inputs.collections.configurations.subperiod_duration_in_hours

"""
    subperiod_duration_in_hours(inputs::AbstractInputs, subperiod::Int)

Return the subperiod duration in hours for a given subperiod.
"""
subperiod_duration_in_hours(inputs::AbstractInputs, subperiod::Int) =
    inputs.collections.configurations.subperiod_duration_in_hours[subperiod]

"""
    run_mode(inputs::AbstractInputs)

Return the run mode.
"""
run_mode(inputs::AbstractInputs) = inputs.args.run_mode

"""
    is_market_clearing(inputs::AbstractInputs)

Return whether the run mode is MARKET_CLEARING or SINGLE_PERIOD_MARKET_CLEARING.
"""
is_market_clearing(inputs::AbstractInputs) =
    run_mode(inputs) in [RunMode.MARKET_CLEARING, RunMode.SINGLE_PERIOD_MARKET_CLEARING]

"""
    is_single_period(inputs::AbstractInputs)

Return whether the run mode is SINGLE_PERIOD_MARKET_CLEARING or SINGLE_PERIOD_HEURISTIC_BID.
"""
is_single_period(inputs::AbstractInputs) =
    run_mode(inputs) in [
        RunMode.SINGLE_PERIOD_MARKET_CLEARING,
        RunMode.SINGLE_PERIOD_HEURISTIC_BID,
    ]

"""
    policy_graph_type(inputs::AbstractInputs)

Return the policy graph type.
"""
policy_graph_type(inputs::AbstractInputs) = inputs.collections.configurations.policy_graph_type

"""
    linear_policy_graph(inputs::AbstractInputs)

Return whether the policy graph is linear.
"""
linear_policy_graph(inputs::AbstractInputs) =
    policy_graph_type(inputs) == Configurations_PolicyGraphType.LINEAR

"""
    cyclic_policy_graph(inputs::AbstractInputs)

Return whether the policy graph is cyclic.
"""
function cyclic_policy_graph(inputs::AbstractInputs)
    if policy_graph_type(inputs) == Configurations_PolicyGraphType.CYCLIC_WITH_NULL_ROOT ||
       policy_graph_type(inputs) == Configurations_PolicyGraphType.CYCLIC_WITH_SEASON_ROOT
        return true
    else
        return false
    end
end

"""
    expected_number_of_repeats_per_node(inputs::AbstractInputs)

Return the expected number of repeats per node.
"""
function expected_number_of_repeats_per_node(inputs::AbstractInputs)
    # If the vector is empty, return 1 as a default value
    if isempty(inputs.collections.configurations.expected_number_of_repeats_per_node)
        return ones(Int, number_of_nodes(inputs))
    else
        return inputs.collections.configurations.expected_number_of_repeats_per_node
    end
end

"""
    expected_number_of_repeats_per_node(inputs::AbstractInputs, node::Int)

Return the expected number of repeats for a given node.
"""
function expected_number_of_repeats_per_node(inputs::AbstractInputs, node::Int)
    # If the vector is empty, return 1 as a default value
    if isempty(inputs.collections.configurations.expected_number_of_repeats_per_node)
        return 1
    else
        return inputs.collections.configurations.expected_number_of_repeats_per_node[node]
    end
end

"""
    use_binary_variables(inputs::AbstractInputs, run_time_options)

Return whether binary variables should be used.
"""
function use_binary_variables(inputs::AbstractInputs, run_time_options)
    ivr = integer_variable_representation(inputs, run_time_options)
    return ivr == Configurations_IntegerVariableRepresentation.CALCULATE_NORMALLY ||
           ivr == Configurations_IntegerVariableRepresentation.FROM_EX_ANTE_PHYSICAL
end

"""
    intra_period_chronological_constraints(inputs::AbstractInputs)

Return the representation of the constraints that link consecutive subperiods within a period.
"""
intra_period_chronological_constraints(inputs::AbstractInputs) =
    inputs.collections.configurations.intra_period_chronological_constraints

"""
    ignore_intra_period_chronology(inputs::AbstractInputs)

Return whether the constraints that link consecutive subperiods are ignored.
"""
ignore_intra_period_chronology(inputs::AbstractInputs) =
    intra_period_chronological_constraints(inputs) == Configurations_IntraPeriodChronologicalConstraints.IGNORE

"""
    cyclic_intra_period_chronology(inputs::AbstractInputs)

Return whether the last subperiod is treated as the predecessor of the first subperiod.
"""
cyclic_intra_period_chronology(inputs::AbstractInputs) =
    intra_period_chronological_constraints(inputs) == Configurations_IntraPeriodChronologicalConstraints.CYCLIC

"""
    reads_thermal_initial_conditions(inputs::AbstractInputs)

Return whether the thermal unit initial conditions are used anywhere in the study.
This only happens under `FREE_START`, in a linear policy graph.
"""
reads_thermal_initial_conditions(inputs::AbstractInputs) =
    intra_period_chronological_constraints(inputs) == Configurations_IntraPeriodChronologicalConstraints.FREE_START &&
    linear_policy_graph(inputs)

"""
    use_thermal_initial_conditions(inputs::AbstractInputs, node::Int)

Return whether the thermal unit initial conditions constrain the first subperiod of the given node.
This only happens under `FREE_START`, in a linear policy graph, at the first node.
"""
use_thermal_initial_conditions(inputs::AbstractInputs, node::Int) =
    reads_thermal_initial_conditions(inputs) && node == 1

"""
    previous_subperiod(inputs::AbstractInputs, subperiod::Int)

Return the subperiod that precedes `subperiod` within the period, or `nothing` if it has no predecessor.
Under `CYCLIC`, the last subperiod is the predecessor of the first one.
"""
function previous_subperiod(inputs::AbstractInputs, subperiod::Int)
    if subperiod > 1
        return subperiod - 1
    elseif cyclic_intra_period_chronology(inputs)
        return number_of_subperiods(inputs)
    end
    return nothing
end

"""
    subperiods_with_predecessor(inputs::AbstractInputs)

Return the subperiods that have a predecessor within the period. Under `CYCLIC`, these are all subperiods.
"""
subperiods_with_predecessor(inputs::AbstractInputs) =
    [b for b in subperiods(inputs) if !isnothing(previous_subperiod(inputs, b))]

"""
    cycle_discount_rate(inputs::AbstractInputs)

Return the cycle discount rate.
"""
cycle_discount_rate(inputs::AbstractInputs) = inputs.collections.configurations.cycle_discount_rate

"""
    period_discount_rate(inputs::AbstractInputs)

Return the discount rate per period.
"""
function period_discount_rate(inputs::AbstractInputs)
    return 1 - ((1 - cycle_discount_rate(inputs))^(1 / periods_per_year(inputs)))
end

"""
    cycle_duration_in_hours(inputs::AbstractInputs)

Return the cycle duration in hours.
"""
cycle_duration_in_hours(inputs::AbstractInputs) =
    inputs.collections.configurations.cycle_duration_in_hours

"""
    iterate_nash_equilibrium(inputs::AbstractInputs)

Return whether the Nash equilibrium should be calculated.
"""
iterate_nash_equilibrium(inputs::AbstractInputs) =
    bid_processing(inputs) == Configurations_BidProcessing.ITERATED_BIDS_FROM_MAXIMIZE_REVENUE_EQUILIBRIUM

"""
    max_iteration_nash_equilibrium(inputs::AbstractInputs)

Return the maximum number of iterations for the Nash equilibrium.
"""
max_iteration_nash_equilibrium(inputs::AbstractInputs) =
    inputs.collections.configurations.max_iteration_nash_equilibrium

"""
    nash_equilibrium_iteration(inputs::AbstractInputs, run_time_options::RunTimeOptions)

Return the Nash equilibrium iteration.
"""
nash_equilibrium_iteration(inputs::AbstractInputs, run_time_options::RunTimeOptions) =
    run_time_options.nash_equilibrium_iteration

iteration_with_aggregate_buses(inputs::AbstractInputs) =
    max_rev_equilibrium_bus_aggregation_type(inputs) ==
    Configurations_MaxRevEquilibriumBusAggregationType.AGGREGATE_ALL_BUSES

"""
    parp_max_lags(inputs::AbstractInputs)

Return the maximum number of lags in the PAR(p) model.
"""
parp_max_lags(inputs::AbstractInputs) = inputs.collections.configurations.parp_max_lags

"""
    renewable_scenarios_files(inputs::AbstractInputs)

Return which renewable scenarios files should be read.
"""
renewable_scenarios_files(inputs::AbstractInputs) =
    inputs.collections.configurations.renewable_scenarios_files

"""
    read_ex_ante_renewable_file(inputs::AbstractInputs)

Return whether the ex-ante renewable file should be read.
"""
function read_ex_ante_renewable_file(inputs::AbstractInputs)
    return renewable_scenarios_files(inputs) in [
        Configurations_UncertaintyScenariosFiles.ONLY_EX_ANTE,
        Configurations_UncertaintyScenariosFiles.EX_ANTE_AND_EX_POST,
    ]
end

"""
    read_ex_post_renewable_file(inputs::AbstractInputs)

Return whether the ex-ante renewable file should be read.
"""
function read_ex_post_renewable_file(inputs::AbstractInputs)
    return renewable_scenarios_files(inputs) in [
        Configurations_UncertaintyScenariosFiles.ONLY_EX_POST,
        Configurations_UncertaintyScenariosFiles.EX_ANTE_AND_EX_POST,
    ]
end

"""
    inflow_model(inputs::AbstractInputs)

Return the inflow model type.
"""
inflow_model(inputs::AbstractInputs) =
    inputs.collections.configurations.inflow_model

"""
    inflow_scenarios_files(inputs::AbstractInputs)

Return which inflow scenarios files should be read.
"""
inflow_scenarios_files(inputs::AbstractInputs) =
    inputs.collections.configurations.inflow_scenarios_files

"""
    read_ex_ante_inflow_file(inputs::AbstractInputs)

Return whether the ex-ante inflow file should be read.
"""
function read_ex_ante_inflow_file(inputs::AbstractInputs)
    return inflow_scenarios_files(inputs) in [
        Configurations_UncertaintyScenariosFiles.ONLY_EX_ANTE,
        Configurations_UncertaintyScenariosFiles.EX_ANTE_AND_EX_POST,
    ]
end

"""
    read_ex_post_inflow_file(inputs::AbstractInputs)

Return whether the ex-ante inflow file should be read.
"""
function read_ex_post_inflow_file(inputs::AbstractInputs)
    return inflow_scenarios_files(inputs) in [
        Configurations_UncertaintyScenariosFiles.ONLY_EX_POST,
        Configurations_UncertaintyScenariosFiles.EX_ANTE_AND_EX_POST,
    ]
end

"""
    demand_scenarios_files(inputs::AbstractInputs)

Return which demand scenarios files should be read.
"""
demand_scenarios_files(inputs::AbstractInputs) =
    inputs.collections.configurations.demand_scenarios_files

"""
    read_ex_ante_demand_file(inputs::AbstractInputs)

Return whether the ex-ante demand file should be read.
"""
function read_ex_ante_demand_file(inputs::AbstractInputs)
    return demand_scenarios_files(inputs) in [
        Configurations_UncertaintyScenariosFiles.ONLY_EX_ANTE,
        Configurations_UncertaintyScenariosFiles.EX_ANTE_AND_EX_POST,
    ]
end

"""
    read_ex_post_demand_file(inputs::AbstractInputs)

Return whether the ex-ante demand file should be read.
"""
function read_ex_post_demand_file(inputs::AbstractInputs)
    return demand_scenarios_files(inputs) in [
        Configurations_UncertaintyScenariosFiles.ONLY_EX_POST,
        Configurations_UncertaintyScenariosFiles.EX_ANTE_AND_EX_POST,
    ]
end

"""
    read_ex_ante_file(files_to_read::Configurations_UncertaintyScenariosFiles.T)

Return whether the ex-ante file should be read.
"""
read_ex_ante_file(files_to_read::Configurations_UncertaintyScenariosFiles.T) =
    files_to_read in [
        Configurations_UncertaintyScenariosFiles.ONLY_EX_ANTE,
        Configurations_UncertaintyScenariosFiles.EX_ANTE_AND_EX_POST,
    ]

"""
    read_ex_post_file(files_to_read::Configurations_UncertaintyScenariosFiles.T)

Return whether the ex-post file should be read.
"""
read_ex_post_file(files_to_read::Configurations_UncertaintyScenariosFiles.T) =
    files_to_read in [
        Configurations_UncertaintyScenariosFiles.ONLY_EX_POST,
        Configurations_UncertaintyScenariosFiles.EX_ANTE_AND_EX_POST,
    ]

"""
    read_inflow_from_file(inputs::AbstractInputs)

Return whether inflow should be read from a file.
"""
function read_inflow_from_file(inputs::AbstractInputs)
    return inputs.collections.configurations.inflow_model ==
           Configurations_InflowModel.READ_INFLOW_FROM_FILE
end

"""
    fit_parp_model(inputs::AbstractInputs)

Return whether the PAR(p) model should be fitted for historical inflow data.
"""
function fit_parp_model(inputs::AbstractInputs)
    return inputs.collections.configurations.inflow_model ==
           Configurations_InflowModel.FIT_PARP_MODEL_FROM_DATA
end

"""
    read_parp_coefficients(inputs::AbstractInputs)

Return whether the PAR(p) coefficients should be read from files.
"""
function read_parp_coefficients(inputs::AbstractInputs)
    return inputs.collections.configurations.inflow_model ==
           Configurations_InflowModel.READ_PARP_COEFFICIENTS
end

"""
    read_bids_from_file(inputs::AbstractInputs)

Return whether bids should be read from a file.
"""
function read_bids_from_file(inputs::AbstractInputs)
    no_file_model_types = [
        Configurations_ConstructionType.SKIP,
        Configurations_ConstructionType.COST_BASED,
    ]
    if construction_type_ex_ante_physical(inputs) in no_file_model_types &&
       construction_type_ex_ante_commercial(inputs) in no_file_model_types &&
       construction_type_ex_post_physical(inputs) in no_file_model_types &&
       construction_type_ex_post_commercial(inputs) in no_file_model_types
        return false
    end
    return bid_processing(inputs) == Configurations_BidProcessing.READ_BIDS_FROM_FILE
end

"""
    generate_heuristic_bids_for_clearing(inputs::AbstractInputs)

Return whether heuristic bids should be generated for clearing.
"""
function generate_heuristic_bids_for_clearing(inputs::AbstractInputs)
    if run_mode(inputs) == RunMode.SINGLE_PERIOD_HEURISTIC_BID
        return true
    end
    no_file_model_types = [
        Configurations_ConstructionType.SKIP,
        Configurations_ConstructionType.COST_BASED,
    ]
    if construction_type_ex_ante_physical(inputs) in no_file_model_types &&
       construction_type_ex_ante_commercial(inputs) in no_file_model_types &&
       construction_type_ex_post_physical(inputs) in no_file_model_types &&
       construction_type_ex_post_commercial(inputs) in no_file_model_types
        return false
    end
    heuristic_bid_processing_types = [
        Configurations_BidProcessing.PARAMETERIZED_HEURISTIC_BIDS,
        Configurations_BidProcessing.ITERATED_BIDS_FROM_SUPPLY_FUNCTION_EQUILIBRIUM,
    ]
    return bid_processing(inputs) in heuristic_bid_processing_types
end

function is_any_construction_type_cost_based(
    inputs::AbstractInputs;
    run_time_options::RunTimeOptions = RunTimeOptions(),
)
    # Overwrite the construction type if the run mode is reference curve
    if is_reference_curve(inputs, run_time_options)
        return true
    end
    return construction_type_ex_ante_physical(inputs) == Configurations_ConstructionType.COST_BASED ||
           construction_type_ex_ante_commercial(inputs) == Configurations_ConstructionType.COST_BASED ||
           construction_type_ex_post_physical(inputs) == Configurations_ConstructionType.COST_BASED ||
           construction_type_ex_post_commercial(inputs) == Configurations_ConstructionType.COST_BASED
end

function need_demand_price_input_data(inputs::AbstractInputs)
    return is_mincost(inputs) ||
           (is_market_clearing(inputs) && generate_heuristic_bids_for_clearing(inputs)) ||
           (is_market_clearing(inputs) && is_any_construction_type_cost_based(inputs)) ||
           run_mode(inputs) == RunMode.SINGLE_PERIOD_HEURISTIC_BID
end

function is_any_construction_type_hybrid(inputs::AbstractInputs, run_time_options::RunTimeOptions)
    # Overwrite the construction type if the run mode is reference curve
    if is_reference_curve(inputs, run_time_options)
        return false
    end
    return construction_type_ex_ante_physical(inputs) == Configurations_ConstructionType.HYBRID ||
           construction_type_ex_ante_commercial(inputs) == Configurations_ConstructionType.HYBRID ||
           construction_type_ex_post_physical(inputs) == Configurations_ConstructionType.HYBRID ||
           construction_type_ex_post_commercial(inputs) == Configurations_ConstructionType.HYBRID
end

"""
    bid_price_validation(inputs::AbstractInputs)

Return the bid price validation strategy.
"""
bid_price_validation(inputs::AbstractInputs) = inputs.collections.configurations.bid_price_validation

"""
    bid_processing(inputs::AbstractInputs)

Return the bid processing strategy.
"""
bid_processing(inputs::AbstractInputs) = inputs.collections.configurations.bid_processing

"""
    max_rev_equilibrium_bus_aggregation_type(inputs::AbstractInputs)

Return the maximum revenue equilibrium bus aggregation type.
"""
max_rev_equilibrium_bus_aggregation_type(inputs::AbstractInputs) =
    inputs.collections.configurations.max_rev_equilibrium_bus_aggregation_type

"""
    max_rev_equilibrium_bid_initialization(inputs::AbstractInputs)

Return the maximum revenue equilibrium bid initialization strategy.
"""
max_rev_equilibrium_bid_initialization(inputs::AbstractInputs) =
    inputs.collections.configurations.max_rev_equilibrium_bid_initialization

"""
    use_virtual_reservoirs(inputs::AbstractInputs)

Return whether virtual reservoirs are used in clearing.
"""
use_virtual_reservoirs(inputs::AbstractInputs) = number_of_elements(inputs, VirtualReservoir) > 0

"""
    should_build_reference_curve(inputs::AbstractInputs)

Return whether the reference curve should be built.
"""
function should_build_reference_curve(inputs::AbstractInputs)
    if bid_processing(inputs) == Configurations_BidProcessing.READ_BIDS_FROM_FILE
        return false
    end
    if !use_virtual_reservoirs(inputs)
        return false
    end
    return true
end

"""
    should_run_supply_function_equilibrium(inputs::AbstractInputs)

Return whether the Nash equilibrium from hydro reference curve should be run.
"""
function should_run_supply_function_equilibrium(inputs::AbstractInputs)
    return bid_processing(inputs) == Configurations_BidProcessing.ITERATED_BIDS_FROM_SUPPLY_FUNCTION_EQUILIBRIUM
end

"""
    construction_type_ex_ante_physical(inputs::AbstractInputs)

Return the ex-ante physical clearing model type.
"""
construction_type_ex_ante_physical(inputs::AbstractInputs) =
    inputs.collections.configurations.construction_type_ex_ante_physical

"""
    construction_type_ex_ante_commercial(inputs::AbstractInputs)

Return the ex-ante commercial clearing model type.
"""
construction_type_ex_ante_commercial(inputs::AbstractInputs) =
    inputs.collections.configurations.construction_type_ex_ante_commercial

"""
    construction_type_ex_post_physical(inputs::AbstractInputs)

Return the ex-post physical clearing model type.
"""
construction_type_ex_post_physical(inputs::AbstractInputs) =
    inputs.collections.configurations.construction_type_ex_post_physical

"""
    construction_type_ex_post_commercial(inputs::AbstractInputs)

Return the ex-post commercial clearing model type.
"""
construction_type_ex_post_commercial(inputs::AbstractInputs) =
    inputs.collections.configurations.construction_type_ex_post_commercial

"""
    integer_variable_representation_mincost(inputs::AbstractInputs)

Return the clearing integer variables type for mincost.
"""
integer_variable_representation_mincost(inputs::AbstractInputs) =
    inputs.collections.configurations.integer_variable_representation_mincost

"""
    integer_variable_representation_ex_ante_physical(inputs::AbstractInputs)

Return the clearing integer variables type for ex-ante physical.
"""
integer_variable_representation_ex_ante_physical(inputs::AbstractInputs) =
    inputs.collections.configurations.integer_variable_representation_ex_ante_physical

"""
    integer_variable_representation_ex_ante_commercial(inputs::AbstractInputs)

Return the clearing integer variables type for ex-ante commercial.
"""
integer_variable_representation_ex_ante_commercial(inputs::AbstractInputs) =
    inputs.collections.configurations.integer_variable_representation_ex_ante_commercial

"""
    integer_variable_representation_ex_post_physical(inputs::AbstractInputs)

Return the clearing integer variables type for ex-post physical.
"""
integer_variable_representation_ex_post_physical(inputs::AbstractInputs) =
    inputs.collections.configurations.integer_variable_representation_ex_post_physical

"""
    integer_variable_representation_ex_post_commercial(inputs::AbstractInputs)

Return the clearing integer variables type for ex-post commercial.
"""
integer_variable_representation_ex_post_commercial(inputs::AbstractInputs) =
    inputs.collections.configurations.integer_variable_representation_ex_post_commercial

"""
    network_representation_mincost(inputs::AbstractInputs)

Return the network representation for the mincost model.
"""
network_representation_mincost(inputs::AbstractInputs) =
    inputs.collections.configurations.network_representation_mincost

"""
    network_representation_ex_ante_physical(inputs::AbstractInputs)

Return the network representation for the ex-ante physical model.
"""
network_representation_ex_ante_physical(inputs::AbstractInputs) =
    inputs.collections.configurations.network_representation_ex_ante_physical

"""
    network_representation_ex_ante_commercial(inputs::AbstractInputs)

Return the network representation for the ex-ante commercial model.
"""
network_representation_ex_ante_commercial(inputs::AbstractInputs) =
    inputs.collections.configurations.network_representation_ex_ante_commercial

"""
    network_representation_ex_post_physical(inputs::AbstractInputs)

Return the network representation for the ex-post physical model.
"""
network_representation_ex_post_physical(inputs::AbstractInputs) =
    inputs.collections.configurations.network_representation_ex_post_physical

"""
    network_representation_ex_post_commercial(inputs::AbstractInputs)

Return the network representation for the ex-post commercial model.
"""
network_representation_ex_post_commercial(inputs::AbstractInputs) =
    inputs.collections.configurations.network_representation_ex_post_commercial

"""
    use_scaled_fcf_in_clearing(inputs::AbstractInputs)

Return whether the FCF should be used in clearing.
"""
function use_scaled_fcf_in_clearing(inputs::AbstractInputs)
    if market_clearing_tiebreaker_weight_for_fcf(inputs) == 0.0
        return false
    elseif use_virtual_reservoirs(inputs)
        return true
    else
        return false
    end
end

"""
    settlement_type(inputs::AbstractInputs)

Return the settlement type.
"""
settlement_type(inputs::AbstractInputs) = inputs.collections.configurations.settlement_type

"""
    demand_deficit_cost(inputs::AbstractInputs)

Return the deficit cost of demands.
"""
demand_deficit_cost(inputs::AbstractInputs) = inputs.collections.configurations.demand_deficit_cost

"""
    market_clearing_tiebreaker_weight_for_om_costs(inputs::AbstractInputs)

Return the market clearing tiebreaker weight applied to physical generation costs.
"""
market_clearing_tiebreaker_weight_for_om_costs(inputs::AbstractInputs) =
    inputs.collections.configurations.market_clearing_tiebreaker_weight_for_om_costs

market_clearing_tiebreaker_weight_for_fcf(inputs::AbstractInputs) =
    inputs.collections.configurations.market_clearing_tiebreaker_weight_for_fcf

"""
    hour_subperiod_map_file(inputs::AbstractInputs)

Return the file with the hour to subperiod map.
"""
hour_subperiod_map_file(inputs::AbstractInputs) = inputs.collections.configurations.hour_subperiod_map_file

"""
    has_hour_subperiod_map(inputs::AbstractInputs)

Return whether the hour to subperiod map file is defined.
"""
has_hour_subperiod_map(inputs::AbstractInputs) = !isnothing(hour_subperiod_map_file(inputs))

"""
    fcf_cuts_file(inputs::AbstractInputs)

Return the file with the FCF cuts.
"""
fcf_cuts_file(inputs::AbstractInputs) = inputs.collections.configurations.fcf_cuts_file

"""
    fcf_cuts_path(inputs::AbstractInputs)

Return the path to the FCF cuts file.
"""
fcf_cuts_path(inputs::AbstractInputs) = joinpath(path_case(inputs), fcf_cuts_file(inputs))

"""
    has_fcf_cuts(inputs::AbstractInputs)

Return whether the FCF cuts file is defined.
"""
has_fcf_cuts_to_read(inputs::AbstractInputs) = !isnothing(fcf_cuts_file(inputs))

"""
    period_season_map_file(inputs::AbstractInputs)

Return the file with the period to season map.
"""
period_season_map_file(inputs::AbstractInputs) = inputs.collections.configurations.period_season_map_file

"""
    has_period_season_map_file(inputs::AbstractInputs)

Return whether the period to season map file is defined.
"""
has_period_season_map_file(inputs::AbstractInputs) = !isnothing(period_season_map_file(inputs))

"""
    virtual_reservoir_correspondence_type(inputs)

Return the type of physical-virtual correspondence for the virtual reservoirs.
"""
virtual_reservoir_correspondence_type(inputs) =
    inputs.collections.configurations.virtual_reservoir_correspondence_type

virtual_reservoir_residual_revenue_split_type(inputs) =
    inputs.collections.configurations.virtual_reservoir_residual_revenue_split_type

is_virtual_reservoir_residual_revenue_split_by_inflow_shares(inputs) =
    virtual_reservoir_residual_revenue_split_type(inputs) ==
    Configurations_VirtualReservoirResidualRevenueSplitType.BY_INFLOW_SHARES

is_virtual_reservoir_residual_revenue_split_by_energy_account_shares(inputs) =
    virtual_reservoir_residual_revenue_split_type(inputs) ==
    Configurations_VirtualReservoirResidualRevenueSplitType.BY_ENERGY_ACCOUNT_SHARES

"""
    bid_price_limit_markup_non_justified_profile(inputs)

Return the bid price limit markup for non-justified profile bids.
"""
bid_price_limit_markup_non_justified_profile(inputs) =
    inputs.collections.configurations.bid_price_limit_markup_non_justified_profile

"""
    bid_price_limit_markup_justified_profile(inputs)

Return the bid price limit markup for justified profile bids.
"""
bid_price_limit_markup_justified_profile(inputs) =
    inputs.collections.configurations.bid_price_limit_markup_justified_profile

"""
    bid_price_limit_markup_non_justified_independent(inputs)

Return the bid price limit markup for non-justified independent bids.
"""
bid_price_limit_markup_non_justified_independent(inputs) =
    inputs.collections.configurations.bid_price_limit_markup_non_justified_independent

"""
    bid_price_limit_markup_justified_independent(inputs)

Return the bid price limit markup for justified independent bids.
"""
bid_price_limit_markup_justified_independent(inputs) =
    inputs.collections.configurations.bid_price_limit_markup_justified_independent

"""
    bid_price_limit_low_reference(inputs)

Return the low reference price for bid price limits.
"""
bid_price_limit_low_reference(inputs) = inputs.collections.configurations.bid_price_limit_low_reference

"""
    bid_price_limit_high_reference(inputs)

Return the high reference price for bid price limits.
"""
bid_price_limit_high_reference(inputs) = inputs.collections.configurations.bid_price_limit_high_reference

"""
    reference_curve_number_of_segments(inputs::AbstractInputs)

Return the number of segments in the reference curve.
"""
reference_curve_number_of_segments(inputs::AbstractInputs) = length(reference_curve_multipliers(inputs))

"""
    reference_curve_multipliers(inputs::AbstractInputs)

Return the fractions of the available energy that define each reference curve segment.
"""
function reference_curve_multipliers(inputs::AbstractInputs)
    multipliers = inputs.collections.configurations.reference_curve_multipliers
    if !isempty(multipliers)
        return multipliers
    end
    number_of_segments = inputs.collections.configurations.reference_curve_number_of_segments
    if number_of_segments == 0
        return Float64[]
    end
    # If the vector is empty, space the multipliers evenly between zero and one
    all_multipliers = range(0.0, 1.0; length = number_of_segments + 1)
    # Remove the first multiplier, which is always 0.0
    return collect(all_multipliers[2:end])
end

"""
    reference_curve_final_segment_price_markup(inputs::AbstractInputs)

Return the final segment price markup for the reference curve.
"""
reference_curve_final_segment_price_markup(inputs::AbstractInputs) =
    inputs.collections.configurations.reference_curve_final_segment_price_markup

"""
    supply_function_equilibrium_min_slope(inputs::AbstractInputs)

Return the minimum slope for the bid curves in the Supply Function Equilibrium.
"""
supply_function_equilibrium_min_slope(inputs::AbstractInputs) =
    inputs.collections.configurations.supply_function_equilibrium_min_slope

"""
    supply_function_equilibrium_max_slope(inputs::AbstractInputs)

Return the maximum slope for the bid curves in the Supply Function Equilibrium.
"""
supply_function_equilibrium_max_slope(inputs::AbstractInputs) =
    inputs.collections.configurations.supply_function_equilibrium_max_slope

"""
    supply_function_equilibrium_max_iterations(inputs)

Return the maximum number of iterations for the Supply Function Equilibrium.
"""
supply_function_equilibrium_max_iterations(inputs::AbstractInputs) =
    inputs.collections.configurations.supply_function_equilibrium_max_iterations

"""
    supply_function_equilibrium_max_cost_multiplier(inputs)

Return the maximum cost multiplier for the Supply Function Equilibrium.
"""
supply_function_equilibrium_max_cost_multiplier(inputs::AbstractInputs) =
    inputs.collections.configurations.supply_function_equilibrium_max_cost_multiplier

"""
    supply_function_equilibrium_force_origin_on_output(inputs)

Return how the Supply Function Equilibrium bid curves are shifted down, as a
`Configurations_SupplyFunctionEquilibriumForcedShift`.
"""
supply_function_equilibrium_force_origin_on_output(inputs::AbstractInputs) =
    inputs.collections.configurations.supply_function_equilibrium_force_origin_on_output

"""
    supply_function_equilibrium_max_curve_points(inputs)

Return the number of points of the price ladder shared by the agents in the Supply Function Equilibrium. Zero keeps the
default, `reference_curve_number_of_segments` times the number of agents.
"""
supply_function_equilibrium_max_curve_points(inputs::AbstractInputs) =
    inputs.collections.configurations.supply_function_equilibrium_max_curve_points

"""
    market_clearing_read_cuts_once_in_cyclic_graph(inputs)

Return whether the clearing models of a cyclic policy graph read the FCF cuts only once, in the first period, instead
of in every period.
"""
market_clearing_read_cuts_once_in_cyclic_graph(inputs::AbstractInputs) =
    inputs.collections.configurations.market_clearing_read_cuts_once_in_cyclic_graph

"""
    market_clearing_clear_solver_data(inputs)

Return whether the HiGHS solver data (basis, factorization) is cleared before each market clearing solve.
"""
market_clearing_clear_solver_data(inputs::AbstractInputs) =
    inputs.collections.configurations.market_clearing_clear_solver_data

"""
    train_mincost_forward_pass_max_depth(inputs)

Return the maximum number of nodes visited by each SDDP forward pass. Zero means no limit.
"""
train_mincost_forward_pass_max_depth(inputs::AbstractInputs) =
    inputs.collections.configurations.train_mincost_forward_pass_max_depth

"""
    integer_variable_representation(inputs::Inputs, run_time_options)

Determine the integer variables representation.
"""
function integer_variable_representation(inputs::AbstractInputs, run_time_options::RunTimeOptions)
    # Always linearize the integer variables for the reference curve run mode
    if is_reference_curve(inputs, run_time_options)
        return Configurations_IntegerVariableRepresentation.LINEARIZE
    elseif is_mincost(inputs, run_time_options)
        return integer_variable_representation_mincost(inputs)
    elseif is_ex_ante_problem(run_time_options)
        if is_physical_problem(run_time_options)
            return integer_variable_representation_ex_ante_physical(inputs)
        elseif is_commercial_problem(run_time_options)
            return integer_variable_representation_ex_ante_commercial(inputs)
        end
    elseif is_ex_post_problem(run_time_options)
        if is_physical_problem(run_time_options)
            return integer_variable_representation_ex_post_physical(inputs)
        elseif is_commercial_problem(run_time_options)
            return integer_variable_representation_ex_post_commercial(inputs)
        end
    else
        # TODO review this. This is what is happening in PRICE TAKER and STRATEGIC BID
        return Configurations_IntegerVariableRepresentation.CALCULATE_NORMALLY
    end
end

"""
    network_representation(inputs::Inputs, run_time_options)

Determine the network representation.
"""
function network_representation(inputs::AbstractInputs, run_time_options)
    if is_mincost(inputs, run_time_options)
        return network_representation_mincost(inputs)
    elseif is_ex_ante_problem(run_time_options)
        if is_physical_problem(run_time_options)
            return network_representation_ex_ante_physical(inputs)
        elseif is_commercial_problem(run_time_options)
            return network_representation_ex_ante_commercial(inputs)
        end
    elseif is_ex_post_problem(run_time_options)
        if is_physical_problem(run_time_options)
            return network_representation_ex_post_physical(inputs)
        elseif is_commercial_problem(run_time_options)
            return network_representation_ex_post_commercial(inputs)
        end
    else
        error("Not implemented")
    end
end

function network_representation(inputs::AbstractInputs, suffix::String)
    clearing_model_subproblem = if occursin("_ex_ante_commercial", suffix)
        RunTime_ClearingSubproblem.EX_ANTE_COMMERCIAL
    elseif occursin("_ex_ante_physical", suffix)
        RunTime_ClearingSubproblem.EX_ANTE_PHYSICAL
    elseif occursin("_ex_post_commercial", suffix)
        RunTime_ClearingSubproblem.EX_POST_COMMERCIAL
    elseif occursin("_ex_post_physical", suffix)
        RunTime_ClearingSubproblem.EX_POST_PHYSICAL
    end
    run_time_options = RunTimeOptions(; clearing_model_subproblem = clearing_model_subproblem)

    return network_representation(inputs, run_time_options)
end

"""
    period_season_map(inputs::AbstractInputs)

Return the period to season map.
"""
period_season_map_cache(inputs::AbstractInputs; period::Int, scenario::Int) =
    inputs.collections.configurations.period_season_map[:, scenario, period]

function is_skipped(inputs::AbstractInputs, construction_type::String)
    if construction_type == "ex_post_physical"
        return construction_type_ex_post_physical(inputs) == Configurations_ConstructionType.SKIP
    elseif construction_type == "ex_post_commercial"
        return construction_type_ex_post_commercial(inputs) == Configurations_ConstructionType.SKIP
    elseif construction_type == "ex_ante_physical"
        return construction_type_ex_ante_physical(inputs) == Configurations_ConstructionType.SKIP
    elseif construction_type == "ex_ante_commercial"
        return construction_type_ex_ante_commercial(inputs) == Configurations_ConstructionType.SKIP
    else
        error(
            "Unknown construction type: $construction_type. Valid options are: \"ex_post_physical\", \"ex_post_commercial\", \"ex_ante_physical\", \"ex_ante_commercial\".",
        )
    end
end

function validate_bidding_group_bids(inputs::AbstractInputs)
    return bid_price_validation(inputs) != Configurations_BidPriceValidation.DO_NOT_VALIDATE
end

function use_bid_price_limits_from_file(inputs::AbstractInputs)
    return bid_price_validation(inputs) == Configurations_BidPriceValidation.VALIDATE_WITH_LIMIT_READ_FROM_FILE
end
