# The files git grep found hosts in that git, honouring .gitattributes, would
# call binary, one per line: the only ones bin/conventions reads for a NUL,
# its own test for a binary file (EC-0049, decision 0048).
#
#   input           git grep -a -n -o -z output, "path NUL line NUL match" lines
#   --rawfile texts git grep -I -l -z output, the files git reads as text
split("\n")
| map(select(. != "") | split("\u0000")[0])
| unique - ($texts | split("\u0000"))
| .[]
