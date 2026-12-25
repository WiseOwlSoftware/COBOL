      *>--- conformance-case
      *> id: use-before-reporting-first-qualifying-declarative-85
      *> rules: [1985-GR-X.5.6.4-1, 1985-GR-X.1.3.8.2-1,
      *>    1985-GR-X.1.3.8.2-3, 1985-SR-XIII.4.9.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.5.6.4 GR1: "In applying these rules, only the first
      *> qualifying declarative will be selected for execution."
      *> §1985:X.5.6.4 GR1a: "The declarative within the program that
      *> contains the statement which caused the qualifying condition."
      *> §1985:X.5.6.4 GR1b: "The declarative in which the GLOBAL phrase
      *> is specified and which is within the program directly
      *> containing the program which was last examined for a qualifying
      *> declarative."
      *> §1985:X.5.6.4 GR1c: "Any declarative selected by applying rule
      *> 1b to each more inclusive containing program until rule 1b is
      *> applied to the outermost program."
      *> Every program names itself and generates the detail DTL of the
      *> global report. A holds B and E, B holds C, C holds D, E holds
      *> F. A and B have a GLOBAL declarative for DTL, C one that is not
      *> GLOBAL, D, E and F none. E has a declarative for DT2, another
      *> report group, which no program generates.
      *> B runs its own (a), and it alone. C runs its own. D has none
      *> and that of C is not GLOBAL, so the one of B is next (c). E has
      *> none for DTL, so the one of A (b); F has none, E none, so the one of A
      *> (c).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. URPA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "URPA.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF GLOBAL REPORT IS R.
       REPORT SECTION.
       RD  R GLOBAL.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "LINE".
       01  DT2 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "MORE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       UD SECTION.
           USE GLOBAL BEFORE REPORTING DTL.
       UD-P.
           DISPLAY "DECLARATIVE OF A".
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT RPTF.
           INITIATE R.
           CALL "URPB".
           CALL "URPE".
           TERMINATE R.
           CLOSE RPTF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. URPB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UD SECTION.
           USE GLOBAL BEFORE REPORTING DTL.
       UD-P.
           DISPLAY "DECLARATIVE OF B".
       END DECLARATIVES.
       M SECTION.
       P-1.
           DISPLAY "B".
           GENERATE DTL.
           CALL "URPC".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. URPC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UD SECTION.
           USE BEFORE REPORTING DTL.
       UD-P.
           DISPLAY "DECLARATIVE OF C".
       END DECLARATIVES.
       M SECTION.
       P-1.
           DISPLAY "C".
           GENERATE DTL.
           CALL "URPD".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. URPD.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "D".
           GENERATE DTL.
           EXIT PROGRAM.
       END PROGRAM URPD.
       END PROGRAM URPC.
       END PROGRAM URPB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. URPE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UD SECTION.
           USE BEFORE REPORTING DT2.
       UD-P.
           DISPLAY "DECLARATIVE OF E".
       END DECLARATIVES.
       M SECTION.
       P-1.
           DISPLAY "E".
           GENERATE DTL.
           CALL "URPF".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. URPF.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "F".
           GENERATE DTL.
           EXIT PROGRAM.
       END PROGRAM URPF.
       END PROGRAM URPE.
       END PROGRAM URPA.
