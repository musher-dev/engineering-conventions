# The domains the conventions declaration lists in [[hostnames]] (EC-0049),
# one per line, in lower case: the ones bin/conventions searches every text
# file for hosts under (decision 0048).
#
#   input           .repo/conventions.toml as conftest parse reads it
#   --arg pattern   DOMAIN_PATTERN from bin/conventions: a domain of that
#                   shape is safe inside the search pattern
#
# The pattern's $ also matches before a final newline, so a domain with a
# newline in it is left out explicitly. src/conventions_tools/run.py selects
# the same domains.
[.hostnames | arrays | .[] | objects | .domain | strings | ascii_downcase
  | select(test($pattern) and (contains("\n") | not))]
| unique
| .[]
