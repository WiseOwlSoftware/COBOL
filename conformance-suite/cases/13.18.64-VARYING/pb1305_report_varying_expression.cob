      *>--- conformance-case
      *> id: pb1305_report_varying_expression
      *> rules: [GR-13.18.64.4-3, GR-13.18.64.4-5, FMT-13.18.64.2,
      *>    2002-GR-13.16.62.3-5, 2014-GR-13.18.64.3-5,
      *>    2014-FMT-13.18.64.1, 2002-FMT-13.16.62.1]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, A.4.11, A.4.12, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
       >>TURN EC-REPORT-VARYING CHECKING ON
      *> kb/Work PB1305 - a report VARYING clause whose FROM / BY is an
      *> arithmetic expression with an operator, a nonzero-scale operand
      *> or a floating-point operand, and a noninteger value that raises
      *> EC-REPORT-VARYING.
      *>
      *> "VARYING { data-name-1 [ FROM arithmetic-expression-1 ]
      *> [ BY arithmetic-expression-2 ] } ..."   (§2002:13.16.62.1)
      *> "Each entry containing a VARYING clause establishes an
      *> independent temporary integer data item that shall be large
      *> enough to contain the maximum expected value."
      *>   (§2002:13.16.62.3 GR1)
      *> "For the first occurrence, the value of arithmetic-expression-1
      *> is moved to data-name-1."   (§2002:13.16.62.3 GR3a)
      *> "For the second and subsequent occurrences, the value of
      *> arithmetic-expression-2 is added to data-name-1."
      *>   (§2002:13.16.62.3 GR3b)
      *> "If the evaluation of arithmetic-expression-1 or
      *> arithmetic-expression-2 produces a non-integer value and the
      *> VARYING clause was specified in a report description entry,
      *> the EC-REPORT-VARYING exception condition is set to exist"
      *>   (§2002:13.16.62.3 GR5)
      *>
      *> DERIVATION. ARITHMETIC IS STANDARD is in effect, so an
      *> expression is an integer when its value is one (§2002:5.4 GR3b).
      *> DET-A  FROM 2 * 3 - 5 BY 4 - 2 and DET-B FROM 1 BY WS-F (PIC 9V9
      *>        VALUE 2.0, an integer value) raise nothing.
      *> DET-D  FROM 7 / 2 = 3.5, a noninteger: EC-REPORT-VARYING is
      *>        raised (checking is ON), the declarative displays its
      *>        name, and RESUME AT NEXT STATEMENT continues after the
      *>        GENERATE (§2002:14.5.12.1.1). The report file is not read
      *>        back: its record structure is the implementor's
      *>        (§2002:13.3.4.3 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1305V.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1305v.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-V.
       WORKING-STORAGE SECTION.
       01  WS-F    PIC 9V9 VALUE 2.0.
       REPORT SECTION.
       RD  R-V.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING K FROM 2 * 3 - 5
                   BY 4 - 2 SOURCE K.
       01  DET-B TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING J FROM 1 BY WS-F
                   SOURCE J.
       01  DET-D TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING M FROM 7 / 2
                   SOURCE M.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VX SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-VARYING.
       VX-P.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRT.
           INITIATE R-V.
           GENERATE DET-A.
           GENERATE DET-B.
           GENERATE DET-D.
           DISPLAY "AFTER DET-D".
           TERMINATE R-V.
           CLOSE PRT.
           STOP RUN.
