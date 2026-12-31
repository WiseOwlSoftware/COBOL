- **D-INITIALIZE-FUNCTION-POINTER — INITIALIZE treats a function-pointer as it treats the other pointers.** This entry speaks
  for COBOL-2014 and COBOL-2023. §2023:14.9.20.4 GR5 lists the categories that INITIALIZE sets although a MOVE cannot, and the
  categories that the VALUE phrase reaches without a VALUE clause; function-pointer is in neither list. GR4, GR6 a) and GR6 c)
  of the same clause name it, GR6 a) with the value it takes "because of the VALUE phrase" (§2014:14.9.19.3 is the same). By
  GR5 alone those rules would have nothing to apply to. Wise Owl COBOL reads GR5 with function-pointer in both lists:
  `INITIALIZE` without a phrase, `ALL TO VALUE`, `FUNCTION-POINTER TO VALUE` and `TO DEFAULT` all give a function-pointer the
  address NULL. A record that holds a data-pointer, a program-pointer and a function-pointer is thus cleared as a whole, and
  no old address stays behind in one of them.
  <!--maintainers: `InitializeBinder.QualifiesCategorically`. Pinned by
  `conformance:wiseowl/cases/14.9.20-INITIALIZE/initialize_function_pointer_to_value`. -->
