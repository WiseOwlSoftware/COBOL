      *>--- conformance-case
      *> id: 2014-SR-8_4_1_2_2-6-2
      *> rules: [2014-SR-8.4.1.2.2-6, 2014-GR-9.4-p1, 2002-GR-9.4-p1,
      *>    2002-SR-8.4.1.2.2-6, GR-9.4-p1, SR-8.4.2.3.3-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The violation is a
      *>    word in the source text of the argument"}
      *> control: 2014-SR-8_4_1_2_2-6-2-control
      *> source-format: fixed
      *>---
      *> §2002:9.4, §2014:9.4: "arguments and returned values for
      *> user-defined functions cannot use the word ALL as a subscript".
      *> ADD1F is a user-defined function and its argument is E (ALL).
      *> The control writes an occurrence number there.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADD1F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X + 1
           GOBACK.
       END FUNCTION ADD1F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALL-USER-FUNCTION-ARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADD1F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E PIC 9(4) OCCURS 3 VALUE 5.
       01 R PIC 9(4).
       01 RE PIC ZZZ9.
       PROCEDURE DIVISION.
<<         COMPUTE R = FUNCTION ADD1F (E (ALL))
           MOVE R TO RE
           DISPLAY RE
           STOP RUN.
       END PROGRAM ALL-USER-FUNCTION-ARG.
