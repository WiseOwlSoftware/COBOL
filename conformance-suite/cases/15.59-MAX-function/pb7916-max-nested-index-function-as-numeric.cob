      *>--- conformance-case
      *> id: pb7916-max-nested-index-function-as-numeric
      *> rules: [RV-15.59.1-T1.3, 2014-RV-15.55-T1.3,
      *>    2002-RV-15.47-T1.3]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The argument rule of SQRT states the class of its
      *>    argument, and the rules of the function-identifier send
      *>    to it (SR6 of 2002, SR8 later)"}
      *> control: pb7916_max_min_nested_index_function
      *> source-format: fixed
      *>---
      *> kb/Work PB7916. MAX of an index function and an index data
      *> item is an index function (§2023:15.59.1, §2002:15.47), so
      *> it is not of the class numeric that the argument of SQRT
      *> shall be of (§2023:15.84.3 AR1, §2002:15.68.2 AR1). Refused
      *> at 2002, 2014 and 2023. The control is
      *> pb7916_max_min_nested_index_function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB7916MAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX1 USAGE INDEX.
       01 IX2 USAGE INDEX.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION SQRT
<<           (FUNCTION MAX (FUNCTION MIN (IX1 IX2) IX1))
           STOP RUN.
