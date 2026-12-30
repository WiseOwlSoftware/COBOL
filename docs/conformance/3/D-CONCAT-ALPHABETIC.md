- **D-CONCAT-ALPHABETIC — CONCAT of alphabetic arguments returns an alphabetic value.** §2023:15.18.4 RV3 says so, and the
  table of §2023:15.18.1 too. The list of function types in §2023:15.2 has no alphabetic type, and the summary of functions
  gives CONCAT only the types alphanumeric and national. Wise Owl COBOL follows the clause of the function itself. The
  difference shows where a statement treats alphabetic and alphanumeric operands differently: `MOVE FUNCTION CONCAT (A B) TO
  N`, with alphabetic A and B and a numeric N, is refused, as the MOVE of an alphabetic item to N is. If one argument is
  alphanumeric, the result is alphanumeric.
  <!--maintainers: Pinned by `conformance:cases/14.9.25-MOVE/suite23-move-concat-alphabetic-to-numeric` and
  `conformance:cases/15.18.1-Concatenation-result-type/concat_result_by_argument_class_and_usage`. -->
