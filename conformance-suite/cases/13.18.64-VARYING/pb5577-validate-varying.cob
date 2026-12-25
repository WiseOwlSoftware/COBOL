      *>--- conformance-case
      *> id: pb5577-validate-varying
      *> rules: [FMT-13.18.64.2, GR-13.18.64.4-1, GR-13.18.64.4-2,
      *>    GR-13.18.64.4-3, GR-13.18.64.4-4, GR-14.9.50.4-7,
      *>    GR-13.18.18.4-5, GR-13.18.64.1-p2, 2014-DOC-A.4.13-8,
      *>    2014-FMT-13.16.1, 2014-GR-13.18.18.3-5,
      *>    2014-SR-13.18.64.2-1, 2014-GR-13.18.64.3-1,
      *>    2014-GR-13.18.64.3-3, 2014-GR-13.18.64.3-4,
      *>    2014-FMT-13.18.64.1, 2014-GR-14.9.46.3-7,
      *>    2002-FMT-13.16.62.1, 2002-GR-13.16.62.3-1,
      *>    2002-GR-13.16.62.3-4, 2002-GR-13.16.62.3-2, 2014-GR-13.18.64.3-2, 2002-GR-13.16.62.3-3, 2002-GR-14.8.46.3-7, 2002-GR-13.16.62.3-6,
      *>    2002-GR-13.16.17.3-5, 2002-SR-13.16.62.2-1,
      *>    SR-13.18.64.3-1, DOC-A.4.14-8]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.64 VARYING clause (§2002:13.16.62) in a
      *> VALIDATE statement (§2023:14.9.50). TRV displays its tag and
      *> argument and returns 1, so "TRV(...) = 0" is never true and
      *> records each counter value stage four reads.
      *>   - for each occurrence of ROW, K is FROM 10 for the first
      *>     and adds BY 5 for each later one: 10, 15, 20
      *>     (§2023:13.18.64.4 GR3 a, b); J has neither phrase: 1, 2, 3;
      *>   - P, of the subordinate table SUB, starts FROM K and adds
      *>     BY P, a counter of its own clause (SR3 allows that): K,
      *>     then 2K, for each occurrence of ROW (GR3: established
      *>     for each repetition), so 10 20, 15 30, 20 40;
      *>   - a counter is a subscript of a DESTINATION receiver
      *>     (§2023:13.18.18.4 GR5): OUT-T(J) takes each AMT, so
      *>     OUT-G is 12 14 30;
      *>   - AMT(J) < K is true only for the second occurrence
      *>     (14 < 15): EC-VALIDATE-RELATION, once, at stage five.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V-E PIC +9999.
       LINKAGE SECTION.
       01  TAG           PIC X(4).
       01  V             PIC S9(4).
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TAG V RETURNING RES.
           MOVE V TO V-E
           DISPLAY "  " TAG " " V-E
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION TRV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PV1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  ROW      OCCURS 3 VARYING K FROM 10 BY 5 J.
               10  AMT  PIC 9(2) DESTINATION OUT-T(J)
                        INVALID WHEN FUNCTION TRV("K", K) = 0
                        INVALID WHEN AMT(J) < K.
               10  SUB  OCCURS 2 VARYING P FROM K BY P.
                   15  S PIC X
                        INVALID WHEN FUNCTION TRV("P", P) = 0.
       01  OUT-G.
           05  OUT-T    PIC 9(2) OCCURS 3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-RELATION SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R.
           DISPLAY "  EC-VALIDATE-RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE "12ab14cd30ef" TO REC
           VALIDATE REC
           DISPLAY OUT-G
           STOP RUN.
       END PROGRAM PV1.
