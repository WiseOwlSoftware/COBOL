      *>--- conformance-case
      *> id: pb5577-validate-status-stages
      *> rules: [FMT-13.18.62.2, SR-13.18.62.3-9, GR-13.18.62.4-1,
      *>    GR-13.18.62.4-2, GR-13.18.62.4-3, GR-13.18.62.4-4,
      *>    GR-13.18.62.4-5, GR-13.18.62.4-6, GR-13.18.62.4-7,
      *>    GR-13.18.62.4-8, GR-14.9.50.4-6, 2014-DOC-A.4.13-6,
      *>    2014-SR-13.18.62.2-9, 2014-GR-13.18.62.3-4,
      *>    2014-GR-13.18.62.3-7, 2014-GR-13.18.62.3-2,
      *>    2014-GR-13.18.62.3-3, 2014-SR-13.18.62.2-4,
      *>    2014-GR-14.9.46.3-5, 2014-GR-14.9.46.3-4,
      *>    2014-FMT-13.18.62.1, 2014-GR-14.9.46.3-6, 2002-FMT-13.14.1,
      *>    2002-GR-14.8.46.3-5, 2002-FMT-13.16.60.1,
      *>    2002-GR-13.16.60.3-2, FMT-13.16.2, GR-14.9.50.4-5,
      *>    2002-SR-13.16.60.2-3, SR-13.18.62.3-4, GR-14.9.50.4-4, 2002-GR-14.8.46.3-7, 2014-GR-14.9.46.3-7,
      *>    2002-SR-13.16.60.2-8, 2002-GR-13.16.60.3-1,
      *>    2014-GR-13.18.62.3-1, 2002-GR-13.16.60.3-3,
      *>    2002-GR-13.16.60.3-4, 2002-GR-13.16.60.3-6,
      *>    2014-GR-13.18.62.3-6, GR-14.9.50.4-7, DOC-A.4.14-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.62 VALIDATE-STATUS clause, applied at stage five
      *> of VALIDATE (§2023:14.9.50.4 GR6 e) in data-division order.
      *> Every expected value follows from the rules:
      *>  GR2/GR3: ERROR takes effect when identifier-2's indicator is not
      *>   valid (on a kind its ON phrase names); NO ERROR when it is.
      *>  GR4: the clause that takes effect moves literal-1 to the
      *>   subject. GR5: the clauses in order until one takes effect.
      *>  GR6: none takes effect and identifier-2 is an element of the
      *>   operand: the subject is INITIALIZEd (spaces); otherwise it is
      *>   unchanged ("*").
      *>  GR7: an occurrence not processed (U(3) beyond N = 2) is neither
      *>   valid nor invalid, so MU(3) is initialized.
      *>  GR8: MT and MU take one status per occurrence of T and U.
      *>  SR9: VAL-STATUS is VALIDATE-STATUS; WHEN is an optional word.
      *>  literal-1 may be a constant-name (§2023:13.10.3 SR2: MT's
      *>   ERR-MARK) and identifier-1 a data item (MR's R-TEXT).
      *>  GR6 e of 14.9.50.4: a group (REC) is invalid on a kind any
      *>   subordinate is.
      *> Run 1: A "1A" invalid on format; B "XYZ" invalid on content
      *>  (88 ... IS INVALID), so ON FORMAT does not take effect and ON
      *>  CONTENT does; T(2) "X" invalid on format.
      *> Run 2: everything valid but U(2) "X": MU(2) initialized.
      *> Run 3: VALIDATE A updates only MA, whose FOR names A.
      *> Run 4: VALIDATE T(2): T(1) and T(3) are no elements of the
      *>  operand, so MT(1) and MT(3) are unchanged; MR names REC, which
      *>  is no element of T(2), so it is unchanged too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577VS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ERR-MARK CONSTANT AS "E".
       01 R-TEXT PIC X VALUE "R".
       01 N PIC 9.
       01 REC.
          05 A PIC 99.
          05 B PIC X(3).
             88 VALUE "XYZ" IS INVALID.
          05 T PIC 9 OCCURS 3.
          05 U PIC 9 OCCURS 1 TO 3 DEPENDING ON N.
       01 MSGS.
          05 MA PIC X(5) VALIDATE-STATUS "A BAD" WHEN ERROR FOR A
                         VAL-STATUS IS "A OK" NO ERROR FOR A.
          05 MB PIC X(5) VALIDATE-STATUS "B FMT" WHEN ERROR ON FORMAT
                           FOR B
                         VALIDATE-STATUS "B CON" WHEN ERROR ON CONTENT
                           FOR B.
          05 MT PIC X OCCURS 3 VALIDATE-STATUS ERR-MARK WHEN ERROR
                         FOR T.
          05 MT2 PIC X VALIDATE-STATUS "2" WHEN ERROR FOR T(2).
          05 MU PIC X OCCURS 3 VALIDATE-STATUS "V" WHEN NO ERROR
                         ON FORMAT CONTENT RELATION FOR U.
          05 MR PIC X VALIDATE-STATUS R-TEXT WHEN ERROR
                         FOR REC.
       PROCEDURE DIVISION.
           MOVE 3 TO N
           MOVE "1AXYZ1X3123" TO REC
           MOVE 2 TO N
           MOVE ALL "*" TO MSGS
           VALIDATE REC
           DISPLAY "[" MSGS "]"
           MOVE 3 TO N
           MOVE "12ABC1231X3" TO REC
           MOVE ALL "*" TO MSGS
           VALIDATE REC
           DISPLAY "[" MSGS "]"
           MOVE "1AXYZ1X3123" TO REC
           MOVE ALL "*" TO MSGS
           VALIDATE A
           DISPLAY "[" MSGS "]"
           MOVE ALL "*" TO MSGS
           VALIDATE T (2)
           DISPLAY "[" MSGS "]"
           STOP RUN.
