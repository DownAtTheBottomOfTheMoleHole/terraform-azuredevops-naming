# Unique suffix boundary behavior

run "suffix_is_reserved_before_the_project_boundary" {
  command = apply

  variables {
    prefix        = [join("", [for index in range(80) : "a"])]
    suffix        = []
    unique_length = 4
    unique_seed   = "u9x7"
  }

  assert {
    condition     = length(output.project.name_unique) == output.project.max_length
    error_message = "The project unique name must remain at its published maximum"
  }

  assert {
    condition     = endswith(output.project.name_unique, "-u9x7")
    error_message = "The complete unique suffix must be retained after truncation"
  }

  assert {
    condition     = output.project.name_unique != output.project.name
    error_message = "A non-empty unique suffix must always produce a distinct name"
  }
}

run "collision_with_the_displaced_tail_is_avoided" {
  command = apply

  variables {
    prefix        = ["${join("", [for index in range(59) : "a"])}-u9x7"]
    suffix        = []
    unique_length = 4
    unique_seed   = "u9x7"
  }

  assert {
    condition     = output.project.name_unique != output.project.name
    error_message = "Suffix reservation must handle a base already ending in the deterministic suffix"
  }

  assert {
    condition     = endswith(output.project.name_unique, "-u9x7")
    error_message = "The collision fallback must still retain the complete suffix"
  }
}

run "maximum_supported_unique_length_fits_the_shortest_contract" {
  command = apply

  variables {
    prefix        = [join("", [for index in range(80) : "a"])]
    suffix        = []
    unique_length = 47
    unique_seed   = join("", [for index in range(47) : index == 0 ? "u" : "9"])
  }

  assert {
    condition     = length(output.organization.name_unique) <= output.organization.max_length
    error_message = "The maximum supported unique token must fit the 49-character organization limit"
  }

  assert {
    condition     = endswith(output.organization.name_unique, var.unique_seed)
    error_message = "The shortest naming contract must retain all 47 unique characters"
  }
}

run "zero_unique_length_adds_no_random_separator" {
  command = apply

  variables {
    environment_tags = ["dev"]
    prefix           = ["dbmh"]
    suffix           = ["shared"]
    unique_length    = 0
    unique_seed      = "ignored"
    work_items       = ["1234"]
  }

  assert {
    condition     = output.project.name_unique == output.project.name
    error_message = "Zero unique length must not append an empty random separator"
  }

  assert {
    condition     = output.environment_basic["development"].name_unique == "development-shared"
    error_message = "Basic environment outputs must preserve their existing configured-suffix behavior"
  }

  assert {
    condition     = output.environment_work_item_basic["development"]["1234"].name_unique == "development-1234-shared"
    error_message = "Basic environment work-item outputs must preserve their configured suffix"
  }
}

run "environment_outputs_remain_distinct_at_the_length_boundary" {
  command = apply

  variables {
    environment_tags = ["dev", "prd"]
    prefix           = [join("", [for index in range(240) : "a"])]
    unique_length    = 4
    unique_seed      = "u9x7"
  }

  assert {
    condition     = output.environment_apply["development"].name != output.environment_apply["production"].name
    error_message = "Environment names must remain distinct across tags even when inputs exceed the project boundary"
  }

  assert {
    condition     = output.environment_apply["development"].name != output.environment_plan["development"].name
    error_message = "Apply and plan environment names must remain distinct at the boundary"
  }

  assert {
    condition     = output.environment_apply["development"].name_unique != output.environment_plan["development"].name_unique
    error_message = "Unique apply and plan environment names must remain distinct at the boundary"
  }

  assert {
    condition     = endswith(output.environment_apply["development"].name_unique, "-u9x7")
    error_message = "Boundary-safe environment apply unique names must retain the configured unique suffix"
  }
}

run "environment_operation_distinction_survives_unique_suffix_reservation" {
  command = apply

  variables {
    environment_tags = ["dev"]
    prefix           = [join("", [for index in range(222) : "a"])]
    unique_length    = 4
    unique_seed      = "u9x7"
  }

  assert {
    condition     = output.environment_apply["development"].name_unique != output.environment_plan["development"].name_unique
    error_message = "Apply and plan unique names must remain distinct when reserving the unique suffix"
  }

  assert {
    condition     = startswith(output.environment_apply["development"].name_unique, "development-apply")
    error_message = "Unique apply names must preserve the operation marker at the project-length boundary"
  }

  assert {
    condition     = startswith(output.environment_plan["development"].name_unique, "development-plan")
    error_message = "Unique plan names must preserve the operation marker at the project-length boundary"
  }
}

run "environment_tag_distinction_survives_maximum_unique_suffix_reservation" {
  command = apply

  variables {
    environment_tags = ["dev", "prd"]
    prefix           = [join("", [for index in range(221) : "a"])]
    unique_length    = 47
    unique_seed      = join("", [for index in range(47) : index == 0 ? "u" : "9"])
  }

  assert {
    condition     = output.environment_apply["development"].name_unique != output.environment_apply["production"].name_unique
    error_message = "Environment apply unique names must remain distinct across tags when reserving the longest supported unique suffix"
  }

  assert {
    condition     = startswith(output.environment_apply["development"].name_unique, "development-apply")
    error_message = "Development apply unique names must preserve the environment marker with long unique suffixes"
  }

  assert {
    condition     = startswith(output.environment_apply["production"].name_unique, "production-apply")
    error_message = "Production apply unique names must preserve the environment marker with long unique suffixes"
  }
}

run "environment_work_item_names_preserve_environment_and_work_item_markers" {
  command = apply

  variables {
    environment_tags = ["dev", "prd"]
    work_items       = ["1111", "2222"]
    prefix           = [join("", [for index in range(240) : "a"])]
    unique_length    = 4
    unique_seed      = "u9x7"
  }

  assert {
    condition     = output.environment_work_item["development"]["1111"].name != output.environment_work_item["production"]["1111"].name
    error_message = "Environment work-item names must remain distinct across environment tags at the project boundary"
  }

  assert {
    condition     = output.environment_work_item["development"]["1111"].name != output.environment_work_item["development"]["2222"].name
    error_message = "Environment work-item names must remain distinct across work items at the project boundary"
  }

  assert {
    condition     = output.environment_work_item["development"]["1111"].name_unique != output.environment_work_item["production"]["1111"].name_unique
    error_message = "Unique environment work-item names must remain distinct across environment tags at the project boundary"
  }

  assert {
    condition     = output.environment_work_item["development"]["1111"].name_unique != output.environment_work_item["development"]["2222"].name_unique
    error_message = "Unique environment work-item names must remain distinct across work items at the project boundary"
  }
}


run "long_work_items_keep_bounded_distinct_environment_names" {
  command = apply

  variables {
    environment_tags = ["dev", "prd"]
    work_items       = [for ending in ["a", "b"] : "${join("", [for index in range(1024) : "w"])}${ending}"]
    unique_length    = 47
    unique_seed      = join("", [for index in range(47) : index == 0 ? "u" : "9"])
  }

  assert {
    condition = alltrue(flatten([for tag, items in output.environment_work_item : [for item, value in items :
      length(value.name) <= 240 && length(value.name_unique) <= 240 &&
      startswith(value.name, "${tag}-") && endswith(value.name_unique, var.unique_seed)
    ]]))
    error_message = "Long work-item identifiers must retain their environment and unique suffix inside the 240-character limit"
  }

  assert {
    condition = (
      length(distinct(flatten([for items in output.environment_work_item : [for value in items : value.name]]))) == 4 &&
      length(distinct(flatten([for items in output.environment_work_item : [for value in items : value.name_unique]]))) == 4
    )
    error_message = "Long work items sharing the same prefix must remain distinct across items and environments"
  }
}

run "environment_unique_names_do_not_alias_existing_suffixes" {
  command = apply

  variables {
    environment_tags = ["dev"]
    work_items       = ["12345"]
    suffix           = ["${join("", [for index in range(217) : "x"])}-u9x7"]
    unique_length    = 4
    unique_seed      = "u9x7"
  }

  assert {
    condition = alltrue([
      output.environment["development"].name_unique != output.environment["development"].name,
      output.environment_apply["development"].name_unique != output.environment_apply["development"].name,
      output.environment_work_item["development"]["12345"].name_unique != output.environment_work_item["development"]["12345"].name
    ])
    error_message = "A unique environment name must differ from a full-length name already ending with its unique token"
  }
}

run "environment_plan_unique_name_does_not_alias_existing_suffix" {
  command = apply

  variables {
    environment_tags = ["dev"]
    suffix           = ["${join("", [for index in range(218) : "x"])}-u9x7"]
    unique_length    = 4
    unique_seed      = "u9x7"
  }

  assert {
    condition     = output.environment_plan["development"].name_unique != output.environment_plan["development"].name
    error_message = "A unique plan environment must differ from a full-length name already ending with its unique token"
  }
}
