package conventions.lib.step_names_test

import data.conventions.lib.step_names
import data.conventions.lib.testdata_test as td

test_a_name_starts_with_a_whole_verb if {
	step_names.admitted("Test") with data.conventions.index as td.index
	step_names.admitted("Check, lint and test the rules") with data.conventions.index as td.index
	step_names.admitted("Type-check the CLI") with data.conventions.index as td.index
	not step_names.admitted("Checksums") with data.conventions.index as td.index
	not step_names.admitted("check the title") with data.conventions.index as td.index
}

test_the_longest_verb_decides_the_phase if {
	step_names.phase("Check out the repository") == "setup" with data.conventions.index as td.index
	step_names.phase("Check the title") == "check" with data.conventions.index as td.index
	step_names.phase("Restore the uv download cache") == "download" with data.conventions.index as td.index
	step_names.phase("Save the uv download cache") == "teardown" with data.conventions.index as td.index
	not step_names.phase("Run the shard") with data.conventions.index as td.index
}

test_a_rejected_verb_is_named_in_any_case if {
	step_names.rejected("run the shard") with data.conventions.index as td.index
	step_names.rejected("Execute, then report") with data.conventions.index as td.index
	not step_names.rejected("Running the shard") with data.conventions.index as td.index
}

test_an_example_is_offered_for_common_actions_only if {
	step_names.example("actions/checkout") == `, e.g. "Check out the repository"`
	step_names.example("example/unknown") == ""
}
