      *>--- conformance-case
      *> id: pb7981_call_counter_arguments
      *> rules: [GR-14.9.4.4-9, SR-14.9.4.3-20, 2002-SR-14.8.4.2-17,
      *>     GR-8.4.3.15.4-1, 2014-SR-14.9.4.2-20, 2014-GR-14.9.4.3-9,
      *>    2014-FMT-13.18.46.1, 2002-GR-14.8.4.3-9,
      *>    2002-GR-8.4.2.14.3-1, 2014-GR-8.4.2.15.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB7981. LINE-COUNTER and LINAGE-COUNTER as arguments
      *> of a program-prototype CALL. No section defines them, so they
      *> do not meet SR3, and no statement stores into them
      *> (§2023:8.4.3.15.3 SR3, §2023:8.4.3.14.3 SR2), so SR20 lets
      *> BY CONTENT be omitted: "if the argument does not meet the
      *> requirements of Syntax rule 3, BY CONTENT is assumed"
      *> (§2023:14.9.4.4 GR9a2), and to a BY VALUE formal parameter
      *> "BY VALUE is assumed" (GR9b).
      *> Each is a data item of an unsigned integer, so it is a
      *> sender of the MOVE of §2023:14.8.2.3.3: into a numeric
      *> formal (N, V), an alphanumeric one (X), a group (G) and a
      *> numeric-edited one (E). The number of digits of LINE-COUNTER is
      *> the implementor's, so X and G show their value.
      *> D1 is printed at line 2 (FIRST DETAIL 2), so LINE-COUNTER is
      *> 2; OPEN sets LINAGE-COUNTER to 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7981C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7981c.dat".
           SELECT G ASSIGN TO "pb7981cg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT R1.
       FD G LINAGE IS 20 LINES.
       01 G-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 7.
       REPORT SECTION.
       RD R1 CONTROL FINAL PAGE LIMIT 10 HEADING 1 FIRST DETAIL 2.
       01 D1 TYPE DE LINE PLUS 1.
          05 COLUMN 1 PIC 999 SOURCE N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F G.
           INITIATE R1.
           GENERATE D1.
           CALL "PB7981N" AS NESTED
               USING LINE-COUNTER LINAGE-COUNTER.
           CALL "PB7981N" AS NESTED
               USING BY CONTENT LINE-COUNTER BY CONTENT LINAGE-COUNTER.
           CALL "PB7981V" AS NESTED
               USING LINE-COUNTER LINAGE-COUNTER.
           CALL "PB7981V" AS NESTED
               USING BY VALUE LINE-COUNTER BY VALUE LINAGE-COUNTER.
           CALL "PB7981X" AS NESTED
               USING LINE-COUNTER LINAGE-COUNTER.
           CALL "PB7981X" AS NESTED
               USING BY CONTENT LINE-COUNTER BY CONTENT LINAGE-COUNTER.
           CALL "PB7981G" AS NESTED
               USING LINE-COUNTER LINAGE-COUNTER.
           CALL "PB7981G" AS NESTED
               USING BY CONTENT LINE-COUNTER BY CONTENT LINAGE-COUNTER.
           CALL "PB7981E" AS NESTED
               USING LINE-COUNTER LINAGE-COUNTER.
           CALL "PB7981E" AS NESTED
               USING BY CONTENT LINE-COUNTER BY CONTENT LINAGE-COUNTER.
           TERMINATE R1.
           CLOSE F G.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7981N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EA PIC Z(5)9.
       01 EB PIC Z(5)9.
       LINKAGE SECTION.
       01 LA PIC 9(6).
       01 LB PIC 9(6).
       PROCEDURE DIVISION USING LA LB.
       SUB-PARA.
           MOVE LA TO EA.
           MOVE LB TO EB.
           DISPLAY "N [" EA "][" EB "]".
           GOBACK.
       END PROGRAM PB7981N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7981V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EA PIC Z(5)9.
       01 EB PIC Z(5)9.
       LINKAGE SECTION.
       01 LA PIC 9(6).
       01 LB PIC 9(6).
       PROCEDURE DIVISION USING BY VALUE LA LB.
       SUB-PARA.
           MOVE LA TO EA.
           MOVE LB TO EB.
           DISPLAY "V [" EA "][" EB "]".
           GOBACK.
       END PROGRAM PB7981V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7981X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EA PIC Z(5)9.
       01 EB PIC Z(5)9.
       LINKAGE SECTION.
       01 LA PIC X(20).
       01 LB PIC X(20).
       PROCEDURE DIVISION USING LA LB.
       SUB-PARA.
           COMPUTE EA = FUNCTION NUMVAL (LA).
           COMPUTE EB = FUNCTION NUMVAL (LB).
           DISPLAY "X [" EA "][" EB "]".
           GOBACK.
       END PROGRAM PB7981X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7981G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EA PIC Z(5)9.
       01 EB PIC Z(5)9.
       LINKAGE SECTION.
       01 LA.
          05 LA1 PIC X(12).
          05 LA2 PIC X(8).
       01 LB.
          05 LB1 PIC X(12).
          05 LB2 PIC X(8).
       PROCEDURE DIVISION USING LA LB.
       SUB-PARA.
           COMPUTE EA = FUNCTION NUMVAL (LA).
           COMPUTE EB = FUNCTION NUMVAL (LB).
           DISPLAY "G [" EA "][" EB "]".
           GOBACK.
       END PROGRAM PB7981G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7981E.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC Z(4)9.99.
       01 LB PIC Z(4)9.99.
       PROCEDURE DIVISION USING LA LB.
       SUB-PARA.
           DISPLAY "E [" LA "][" LB "]".
           GOBACK.
       END PROGRAM PB7981E.
       END PROGRAM PB7981C.
