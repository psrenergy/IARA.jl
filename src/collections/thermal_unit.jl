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
    ThermalUnit

Thermal units are high-level data structures that represent thermal electricity generation.
"""
@collection @kwdef mutable struct ThermalUnit <: AbstractCollection
    label::Vector{String} = []
    has_commitment::Vector{ThermalUnit_HasCommitment.T} = []
    existing::Vector{ThermalUnit_Existence.T} = []
    min_generation::Vector{Float64} = []
    max_generation::Vector{Float64} = []
    om_cost::Vector{Float64} = []
    max_ramp_up::Vector{Optional{Float64}} = []
    max_ramp_down::Vector{Optional{Float64}} = []
    min_uptime::Vector{Optional{Float64}} = []
    max_uptime::Vector{Optional{Float64}} = []
    min_downtime::Vector{Optional{Float64}} = []
    max_startups::Vector{Optional{Int}} = []
    max_shutdowns::Vector{Optional{Int}} = []
    startup_cost::Vector{Float64} = []
    shutdown_cost::Vector{Float64} = []
    commitment_initial_condition::Vector{ThermalUnit_CommitmentInitialCondition.T} = []
    generation_initial_condition::Vector{Optional{Float64}} = []
    uptime_initial_condition::Vector{Optional{Float64}} = []
    downtime_initial_condition::Vector{Optional{Float64}} = []
    # index of the bus to which the thermal unit belongs in the collection Bus
    bus_index::Vector{Int} = []
    # index of the bidding group to which the thermal unit belongs in the collection BiddingGroup
    bidding_group_index::Vector{Int} = []
end

# ---------------------------------------------------------------------
# Collection manipulation
# ---------------------------------------------------------------------

"""
    initialize!(thermal_unit::ThermalUnit, inputs)

Initialize the Thermal Unit collection from the database.
"""
function initialize!(thermal_unit::ThermalUnit, inputs::AbstractInputs)
    num_thermal_units = Quiver.number_of_elements(inputs.db, "ThermalUnit")
    if num_thermal_units == 0
        return nothing
    end

    thermal_unit.label = Quiver.read_scalar_strings(inputs.db, "ThermalUnit", "label")
    thermal_unit.has_commitment =
        convert_to_enum.(
            Quiver.read_scalar_integers(inputs.db, "ThermalUnit", "has_commitment"),
            ThermalUnit_HasCommitment.T,
        )
    thermal_unit.max_ramp_up = Quiver.read_scalar_floats(inputs.db, "ThermalUnit", "max_ramp_up")
    thermal_unit.max_ramp_down = Quiver.read_scalar_floats(inputs.db, "ThermalUnit", "max_ramp_down")
    thermal_unit.min_uptime = Quiver.read_scalar_floats(inputs.db, "ThermalUnit", "min_uptime")
    thermal_unit.max_uptime = Quiver.read_scalar_floats(inputs.db, "ThermalUnit", "max_uptime")
    thermal_unit.min_downtime = Quiver.read_scalar_floats(inputs.db, "ThermalUnit", "min_downtime")
    thermal_unit.max_startups = Quiver.read_scalar_integers(inputs.db, "ThermalUnit", "max_startups")
    thermal_unit.max_shutdowns = Quiver.read_scalar_integers(inputs.db, "ThermalUnit", "max_shutdowns")
    thermal_unit.shutdown_cost = Quiver.read_scalar_floats(inputs.db, "ThermalUnit", "shutdown_cost")
    thermal_unit.commitment_initial_condition =
        convert_to_enum.(
            Quiver.read_scalar_integers(inputs.db, "ThermalUnit", "commitment_initial_condition"),
            ThermalUnit_CommitmentInitialCondition.T,
        )
    thermal_unit.generation_initial_condition =
        Quiver.read_scalar_floats(inputs.db, "ThermalUnit", "generation_initial_condition")
    thermal_unit.uptime_initial_condition =
        Quiver.read_scalar_floats(inputs.db, "ThermalUnit", "uptime_initial_condition")
    thermal_unit.downtime_initial_condition =
        Quiver.read_scalar_floats(inputs.db, "ThermalUnit", "downtime_initial_condition")
    thermal_unit.bus_index = Quiver.scalar_relation_map(inputs.db, "ThermalUnit", "Bus", "id")
    thermal_unit.bidding_group_index = Quiver.scalar_relation_map(inputs.db, "ThermalUnit", "BiddingGroup", "id")

    update_time_series_from_db!(thermal_unit, inputs.db, initial_date_time(inputs))

    return nothing
end

"""
    update_time_series_from_db!(thermal_unit::ThermalUnit, db::Quiver.Database, period_date_time::DateTime)

Update the time series of the Thermal Unit collection from the database.
"""
function update_time_series_from_db!(
    thermal_unit::ThermalUnit,
    db::Quiver.Database,
    period_date_time::DateTime,
)
    date = Dates.format(period_date_time, "yyyymmddHHMMSS")
    thermal_unit.existing =
        @memoized_lru "thermal_unit-existing-$date" convert_to_enum.(
            Quiver.read_time_series_row(
                db,
                "ThermalUnit",
                "parameters",
                "existing";
                date_time = period_date_time,
            ),
            ThermalUnit_Existence.T,
        )
    # An absent min_generation means no minimum.
    thermal_unit.min_generation =
        @memoized_lru "thermal_unit-min_generation-$date" something.(
            Quiver.read_time_series_row(
                db,
                "ThermalUnit",
                "parameters",
                "min_generation";
                date_time = period_date_time,
            ),
            0.0,
        )
    thermal_unit.max_generation =
        @memoized_lru "thermal_unit-max_generation-$date" Quiver.read_time_series_row(
            db,
            "ThermalUnit",
            "parameters",
            "max_generation";
            date_time = period_date_time,
        )
    thermal_unit.om_cost =
        @memoized_lru "thermal_unit-om_cost-$date" Quiver.read_time_series_row(
            db,
            "ThermalUnit",
            "parameters",
            "om_cost";
            date_time = period_date_time,
        )
    # An absent startup_cost means no startup cost.
    thermal_unit.startup_cost =
        @memoized_lru "thermal_unit-startup_cost-$date" something.(
            Quiver.read_time_series_row(
                db,
                "ThermalUnit",
                "parameters",
                "startup_cost";
                date_time = period_date_time,
            ),
            0.0,
        )
    return nothing
end

"""
    add_thermal_unit!(db::Quiver.Database; kwargs...)

Add a Thermal Unit to the database.

Required arguments:

  - `label::String`: Label of the thermal unit
  - `has_commitment::Int64`: Has commitment of the thermal unit
    + `0` [No Commitment] <default>
    + `1` [Has Commitment]
  - `shutdown_cost::Float64`: Shutdown cost of the thermal unit `[\$/event]` <default `0.0`>
  - `commitment_initial_condition::Int64`: Commitment initial condition of the thermal unit
    + `0` [Off]
    + `1` [On]
    + `2` [Undefined] <default>
  - `parameters::DataFrames.DataFrame: A dataframe containing time series attributes (described below).`

Optional arguments:

  - `max_ramp_up::Float64`: Max ramp up of the thermal unit `[MW/min]`
  - `max_ramp_down::Float64`: Max ramp down of the thermal unit `[MW/min]`
  - `min_uptime::Float64`: Min uptime of the thermal unit `[h]`
  - `max_uptime::Float64`: Max uptime of the thermal unit `[h]`
  - `min_downtime::Float64`: Min downtime of the thermal unit `[h]`
  - `max_startups::Int64`: Max startups of the thermal unit
  - `max_shutdowns::Int64`: Max shutdowns of the thermal unit
  - `generation_initial_condition::Float64`: Generation initial condition for ramping of the thermal unit `[MW]`
  - `uptime_initial_condition::Float64`: Uptime initial condition of the thermal unit `[h]`
  - `downtime_initial_condition::Float64`: Downtime initial condition of the thermal unit `[h]`
  - `biddinggroup_id::Int64`: Bidding group of the thermal unit
  - `bus_id::Int64`: Bus of the thermal unit

---

**Time Series Attributes**

Group `parameters`:

  - `date_time::Vector{DateTime}`: date and time of the time series
  - `existing::Vector{Int64}`: Existing of the thermal unit
    + `0` [Does Not Exist]
    + `1` [Exists]
  - `startup_cost::Vector{Float64}`: Startup cost of the thermal unit `[\$/event]`
  - `min_generation::Vector{Float64}`: Min generation of the thermal unit `[MW]`
  - `max_generation::Vector{Float64}`: Max generation of the thermal unit `[MW]`
  - `om_cost::Vector{Float64}`: O&M cost of the thermal unit `[\$/MWh]`

!!! note "Note"
    - `biddinggroup_id` is required if `IARA.RunMode` is not set to `TRAIN_MIN_COST`.
    -  `min_generation` is ignored if `has_commitment` is set to `0`.

Example:
```julia
IARA.add_thermal_unit!(
    db;
    label = "Thermal1",
    parameters = DataFrame(;
        date_time = [DateTime(1)],
        existing = [1],
        max_generation = [20.0],
        om_cost = [10.0],
    ),
    biddinggroup_id = "Thermal Owner",
    bus_id = "Island",
)
```
"""
function add_thermal_unit!(db::Quiver.Database; kwargs...)
    kwargs = Dict(kwargs...)
    parameters_df = pop!(kwargs, :parameters)

    sql_typed_kwargs = build_sql_typed_kwargs(kwargs)
    id = Quiver.create_element!(db, "ThermalUnit"; sql_typed_kwargs...)

    ts_kwargs = build_sql_typed_kwargs(parameters_df)
    Quiver.update_time_series_group!(db, "ThermalUnit", "parameters", id; ts_kwargs...)
    return nothing
end

"""
    update_thermal_unit!(db::Quiver.Database, label::String; kwargs...)

Update the Thermal Unit named 'label' in the database.
"""
function update_thermal_unit!(
    db::Quiver.Database,
    label::String;
    kwargs...,
)
    sql_typed_kwargs = build_sql_typed_kwargs(kwargs)
    Quiver.update_element_by_label!(db, "ThermalUnit", label; sql_typed_kwargs...)
    return db
end

"""
    update_thermal_unit_relation!(db::Quiver.Database, thermal_unit_label::String; collection::String, relation_type::String, related_label::String)

Update the Thermal Unit named 'label' in the database.
"""
function update_thermal_unit_relation!(
    db::Quiver.Database,
    thermal_unit_label::String;
    collection::String,
    relation_type::String,
    related_label::String,
)
    Quiver.update_relation_by_label!(
        db,
        "ThermalUnit",
        collection,
        relation_type,
        thermal_unit_label,
        related_label,
    )
    return db
end

"""
    update_thermal_unit_time_series_parameter!(
        db::Quiver.Database,
        label::String,
        attribute::String,
        value;
        dimensions...
    )

Update a Thermal Unit time series parameter in the database for a given dimension value

Arguments:

  - `db::Quiver.Database`: Database
  - `label::String`: Thermal Unit label
  - `attribute::String`: Attribute name
  - `value`: Value to be updated
  - `dimensions...`: Dimension values

Example:
```julia
IARA.update_thermal_unit_time_series_parameter!(
    db,
    "therm_1",
    "om_cost",
    30.0;
    date_time = DateTime(1), # dimension value
)
```
"""
function update_thermal_unit_time_series_parameter!(
    db::Quiver.Database,
    label::String,
    attribute::String,
    value;
    dimensions...,
)
    Quiver.upsert_time_series_row_by_label!(
        db,
        "ThermalUnit",
        "parameters",
        label;
        dimensions...,
        Symbol(attribute) => value,
    )
    return db
end

"""
    validate(thermal_unit::ThermalUnit)

Validate the Thermal Units' parameters. Return the number of errors found.
"""
function validate(thermal_unit::ThermalUnit)
    num_errors = 0
    for i in 1:length(thermal_unit)
        if isempty(thermal_unit.label[i])
            @error("Thermal Unit Label cannot be empty.")
            num_errors += 1
        end
        if thermal_unit.min_generation[i] < 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Min Generation must be non-negative. Current value is $(thermal_unit.min_generation[i])."
            )
            num_errors += 1
        end
        if thermal_unit.max_generation[i] < 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Max Generation must be non-negative. Current value is $(thermal_unit.max_generation[i])."
            )
            num_errors += 1
        end
        if thermal_unit.om_cost[i] < 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) OM Cost must be non-negative. Current value is $(thermal_unit.om_cost[i])."
            )
            num_errors += 1
        end
        if has_max_ramp_up(thermal_unit, i) && thermal_unit.max_ramp_up[i] <= 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Max Ramp Up must be strictly positive. Current value is $(thermal_unit.max_ramp_up[i])."
            )
            num_errors += 1
        end
        if has_max_ramp_down(thermal_unit, i) && thermal_unit.max_ramp_down[i] <= 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Max Ramp Down must be strictly positive. Current value is $(thermal_unit.max_ramp_down[i])."
            )
            num_errors += 1
        end
        if !isnothing(thermal_unit.min_uptime[i]) && thermal_unit.min_uptime[i] < 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Min Uptime must be non-negative. Current value is $(thermal_unit.min_uptime[i])."
            )
            num_errors += 1
        end
        if !isnothing(thermal_unit.max_uptime[i]) && thermal_unit.max_uptime[i] < 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Max Uptime must be non-negative. Current value is $(thermal_unit.max_uptime[i])."
            )
            num_errors += 1
        end
        if !isnothing(thermal_unit.min_downtime[i]) && thermal_unit.min_downtime[i] < 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Min Downtime must be non-negative. Current value is $(thermal_unit.min_downtime[i])."
            )
            num_errors += 1
        end
        if !isnothing(thermal_unit.max_startups[i]) && thermal_unit.max_startups[i] < 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Max Startups must be non-negative. Current value is $(thermal_unit.max_startups[i])."
            )
            num_errors += 1
        end
        if !isnothing(thermal_unit.max_shutdowns[i]) &&
           thermal_unit.max_shutdowns[i] < 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Max Shutdowns must be non-negative. Current value is $(thermal_unit.max_shutdowns[i])."
            )
            num_errors += 1
        end
        if thermal_unit.startup_cost[i] < 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Startup Cost must be non-negative. Current value is $(thermal_unit.startup_cost[i])."
            )
            num_errors += 1
        end
        if thermal_unit.shutdown_cost[i] < 0
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Shutdown Cost must be non-negative. Current value is $(thermal_unit.shutdown_cost[i])."
            )
            num_errors += 1
        end
        if !isnothing(thermal_unit.generation_initial_condition[i]) &&
           (
            thermal_unit.generation_initial_condition[i] < 0 ||
            thermal_unit.generation_initial_condition[i] > thermal_unit.max_generation[i]
        )
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Generation Initial Condition must be non-negative and less than or equal to Max Generation. Current values are $(thermal_unit.generation_initial_condition[i]) and $(thermal_unit.max_generation[i])."
            )
            num_errors += 1
        end
        if !isnothing(thermal_unit.uptime_initial_condition[i]) &&
           (
            thermal_unit.uptime_initial_condition[i] < 0 ||
            (
                !isnothing(thermal_unit.max_uptime[i]) &&
                thermal_unit.uptime_initial_condition[i] > thermal_unit.max_uptime[i]
            )
        )
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Uptime Initial Condition must be non-negative and less than or equal to Max Uptime. Current values are $(thermal_unit.uptime_initial_condition[i]) and $(thermal_unit.max_uptime[i])."
            )
            num_errors += 1
        end
        if !isnothing(thermal_unit.downtime_initial_condition[i]) &&
           (
            thermal_unit.downtime_initial_condition[i] < 0 ||
            (
                !isnothing(thermal_unit.min_downtime[i]) &&
                thermal_unit.downtime_initial_condition[i] > thermal_unit.min_downtime[i]
            )
        )
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Downtime Initial Condition must be non-negative and less than or equal to Min Downtime. Current values are $(thermal_unit.downtime_initial_condition[i]) and $(thermal_unit.min_downtime[i])."
            )
            num_errors += 1
        end
        if thermal_unit.min_generation[i] > thermal_unit.max_generation[i]
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Min Generation must be less than or equal to Max Generation. Current values are $(thermal_unit.min_generation[i]) and $(thermal_unit.max_generation[i])."
            )
            num_errors += 1
        end
        if !isnothing(thermal_unit.min_uptime[i]) && !isnothing(thermal_unit.max_uptime[i]) &&
           thermal_unit.min_uptime[i] > thermal_unit.max_uptime[i]
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Min Uptime must be less than or equal to Max Uptime. Current values are $(thermal_unit.min_uptime[i]) and $(thermal_unit.max_uptime[i])."
            )
            num_errors += 1
        end
    end
    return num_errors
end

"""
    advanced_validations(inputs::AbstractInputs, thermal_unit::ThermalUnit)

Validate the Thermal Unit within the inputs context. Return the number of errors found.
"""
function advanced_validations(inputs::AbstractInputs, thermal_unit::ThermalUnit)
    buses = index_of_elements(inputs, Bus)
    bidding_groups = index_of_elements(inputs, BiddingGroup)

    num_errors = 0

    # Track heuristic bid warning characteristics
    has_commitment_units = false
    has_startup_cost = false
    has_shutdown_cost = false
    has_max_startups = false
    has_max_shutdowns = false
    has_min_uptime = false
    has_min_downtime = false
    has_generation_initial_condition = false
    has_uptime_initial_condition = false
    has_downtime_initial_condition = false
    has_min_generation = false
    has_ramp_constraints_flag = false
    has_commitment_initial_condition_flag = false

    for i in 1:length(thermal_unit)
        if !(thermal_unit.bus_index[i] in buses)
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Bus ID $(thermal_unit.bus_index[i]) not found."
            )
            num_errors += 1
        end
        if has_relation(thermal_unit.bidding_group_index[i]) &&
           !(thermal_unit.bidding_group_index[i] in bidding_groups)
            @error(
                "Thermal Unit $(thermal_unit.label[i]) Bidding Group ID $(thermal_unit.bidding_group_index[i]) not found."
            )
            num_errors += 1
        end

        if generate_heuristic_bids_for_clearing(inputs)
            if thermal_unit.has_commitment[i] == ThermalUnit_HasCommitment.HAS_COMMITMENT
                has_commitment_units = true
            end
            if thermal_unit.startup_cost[i] > 0
                has_startup_cost = true
            end
            if thermal_unit.shutdown_cost[i] > 0
                has_shutdown_cost = true
            end
            if !isnothing(thermal_unit.max_startups[i])
                has_max_startups = true
            end
            if !isnothing(thermal_unit.max_shutdowns[i])
                has_max_shutdowns = true
            end
            if !isnothing(thermal_unit.min_uptime[i])
                has_min_uptime = true
            end
            if !isnothing(thermal_unit.min_downtime[i])
                has_min_downtime = true
            end
            if !isnothing(thermal_unit.generation_initial_condition[i])
                has_generation_initial_condition = true
            end
            if !isnothing(thermal_unit.uptime_initial_condition[i])
                has_uptime_initial_condition = true
            end
            if !isnothing(thermal_unit.downtime_initial_condition[i])
                has_downtime_initial_condition = true
            end
            if thermal_unit_min_generation(inputs, i) > 0
                has_min_generation = true
            end
            if has_ramp_constraints(thermal_unit, i)
                has_ramp_constraints_flag = true
            end
            if has_commitment_initial_condition(thermal_unit, i)
                has_commitment_initial_condition_flag = true
            end
        end
    end

    # Warn about initial conditions that will not be used
    if !reads_thermal_initial_conditions(inputs)
        units_with_initial_conditions = [
            thermal_unit.label[i] for i in 1:length(thermal_unit) if
            has_commitment_initial_condition(thermal_unit, i) ||
            !isnothing(thermal_unit.generation_initial_condition[i]) ||
            !isnothing(thermal_unit.uptime_initial_condition[i]) ||
            !isnothing(thermal_unit.downtime_initial_condition[i])
        ]
        if !isempty(units_with_initial_conditions)
            max_labels_to_show = 10
            labels_to_show = join(first(units_with_initial_conditions, max_labels_to_show), ", ")
            if length(units_with_initial_conditions) > max_labels_to_show
                labels_to_show *= " and $(length(units_with_initial_conditions) - max_labels_to_show) more"
            end
            @warn(
                "Thermal unit initial conditions are only used under the FREE_START option of " *
                "intra_period_chronological_constraints with a linear policy graph. " *
                "The initial conditions set for the following thermal units will be ignored: $labels_to_show."
            )
        end
    end

    # Print consolidated warning if any characteristics are present
    if generate_heuristic_bids_for_clearing(inputs)
        characteristics = String[]
        if has_commitment_units
            push!(characteristics, "Commitment status")
        end
        if has_startup_cost
            push!(characteristics, "Startup costs")
        end
        if has_shutdown_cost
            push!(characteristics, "Shutdown costs")
        end
        if has_max_startups
            push!(characteristics, "Max Startups")
        end
        if has_max_shutdowns
            push!(characteristics, "Max Shutdowns")
        end
        if has_min_uptime
            push!(characteristics, "Min Uptime")
        end
        if has_min_downtime
            push!(characteristics, "Min Downtime")
        end
        if has_generation_initial_condition
            push!(characteristics, "Generation Initial Condition")
        end
        if has_uptime_initial_condition
            push!(characteristics, "Uptime Initial Condition")
        end
        if has_downtime_initial_condition
            push!(characteristics, "Downtime Initial Condition")
        end
        if has_min_generation
            push!(characteristics, "Min Generation")
        end
        if has_ramp_constraints_flag
            push!(characteristics, "Ramp constraints")
        end
        if has_commitment_initial_condition_flag
            push!(characteristics, "Commitment Initial Condition")
        end

        if !isempty(characteristics)
            characteristics_list = join(["    - " * char for char in characteristics], "\n")
            @warn(
                "Heuristic bids for clearing are enabled. The following thermal unit characteristics are present in the database and will not be reflected in the bids:\n" *
                characteristics_list
            )
        end
    end

    return num_errors
end

# ---------------------------------------------------------------------
# Collection getters
# ---------------------------------------------------------------------

"""
    thermal_unit_min_generation(inputs, idx::Int)

Return the min_generation of the Thermal Unit at index 'idx'.
"""
thermal_unit_min_generation(inputs::AbstractInputs, idx::Int) =
    inputs.collections.thermal_unit.min_generation[idx]

"""
    has_commitment(thermal_unit::ThermalUnit, idx::Int)

Check if the Thermal Unit at index 'idx' has commitment.
"""
has_commitment(thermal_unit::ThermalUnit, idx::Int) =
    thermal_unit.has_commitment[idx] == ThermalUnit_HasCommitment.HAS_COMMITMENT

"""
    has_ramp_constraints(thermal_unit::ThermalUnit, idx::Int)

Check if the Thermal Unit at index 'idx' has ramp constraints.
"""
has_ramp_constraints(thermal_unit::ThermalUnit, idx::Int) =
    has_max_ramp_up(thermal_unit, idx) || has_max_ramp_down(thermal_unit, idx)

"""
    has_max_ramp_up(thermal_unit::ThermalUnit, idx::Int)

Check if the Thermal Unit at index 'idx' has a max ramp up limit.
"""
has_max_ramp_up(thermal_unit::ThermalUnit, idx::Int) =
    !isnothing(thermal_unit.max_ramp_up[idx])

"""
    has_max_ramp_down(thermal_unit::ThermalUnit, idx::Int)

Check if the Thermal Unit at index 'idx' has a max ramp down limit.
"""
has_max_ramp_down(thermal_unit::ThermalUnit, idx::Int) =
    !isnothing(thermal_unit.max_ramp_down[idx])

"""
    has_commitment_initial_condition(thermal_unit::ThermalUnit, idx::Int)

Check if the Thermal Unit at index 'idx' has commitment initial condition.
"""
has_commitment_initial_condition(thermal_unit::ThermalUnit, idx::Int) =
    thermal_unit.commitment_initial_condition[idx] != ThermalUnit_CommitmentInitialCondition.UNDEFINED

function thermal_unit_zone_index(inputs::AbstractInputs, idx::Int)
    return bus_zone_index(inputs, thermal_unit_bus_index(inputs, idx))
end
