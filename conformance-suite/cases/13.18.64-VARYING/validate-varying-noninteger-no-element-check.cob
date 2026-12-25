      *>--- conformance-case
      *> id: validate-varying-noninteger-no-element-check
      *> rules: [GR-13.18.64.4-3, GR-13.18.64.4-6, 2014-GR-13.18.64.3-6,
      *>    2014-GR-14.6.12.1.5-T14.135, 2014-FMT-13.16.1,
      *>    2002-FMT-13.16.62.1, 2014-FMT-13.18.64.1, FMT-13.18.64.2,
      *>    2002-GR-14.5.12.1.5-T14.124, GR-14.6.13.1.6-T13.160]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.64 VARYING clause (§2002:13.16.62) of a table
      *> whose elements have no format, content or relation check (an
      *> alphanumeric item with no validation clause): the VALIDATE
      *> statement still processes each occurrence, and the counter
      *> "is established for each repetition of the associated data item
      *> during each stage of execution of the VALIDATE statement"
      *> (§2023:13.18.64.4 GR3), so a noninteger value of FROM or BY
      *> sets EC-VALIDATE-VARYING and the statement is unsuccessful
      *> (§2023:13.18.64.4 GR6; §2002:13.16.62.3 GR6):
      *>   - FROM 3 / 2 (1.5) raises at the first occurrence;
      *>   - BY 1 / 2 raises at the second;
      *>   - BY 1 / 2 of a table nested in a group table raises;
      *>   - FROM 2 BY 3, both integers, raises nothing;
      *>   - with the checking off nothing is raised.
      *> Each raise runs the declarative once, and RESUME AT NEXT
      *> STATEMENT continues after the VALIDATE. A leg fails if its
      *> declarative line is missing or doubled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VVNOCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R-FROM.
          05 IF1 PIC X OCCURS 3 VARYING VF FROM 3 / 2.
       01 R-BY.
          05 IB1 PIC X OCCURS 3 VARYING VB FROM 1 BY 1 / 2.
       01 R-NEST.
          05 ROW OCCURS 2.
             10 IN1 PIC X OCCURS 2 VARYING VN BY 1 / 2.
       01 R-INT.
          05 II1 PIC X OCCURS 3 VARYING VI FROM 2 BY 3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-VARYING SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-VARYING.
       D-V.
           DISPLAY "  EC-VALIDATE-VARYING"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           MOVE "ABC" TO R-FROM R-BY R-INT
           MOVE "ABCD" TO R-NEST
           >>TURN EC-VALIDATE-VARYING CHECKING ON
           VALIDATE R-FROM
           DISPLAY "from"
           VALIDATE R-BY
           DISPLAY "by"
           VALIDATE R-NEST
           DISPLAY "nested"
           VALIDATE R-INT
           DISPLAY "integers"
           >>TURN EC-VALIDATE-VARYING CHECKING OFF
           VALIDATE R-FROM
           DISPLAY "checking off"
           STOP RUN.
       END PROGRAM VVNOCHK.
