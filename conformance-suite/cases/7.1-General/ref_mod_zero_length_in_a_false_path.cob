      *>--- conformance-case
      *> id: ref_mod_zero_length_in_a_false_path
      *> rules: [GR-7.1-T2.16]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.1 table 2: the REF-MOD-ZERO-LENGTH directive is
      *> processed in the compilation stage, whose input is the
      *> structured compilation group (§2023:7.2.1), and the lines of a
      *> false path are not there. So the length 0 raises
      *> EC-BOUND-REF-MOD (§2023:8.4.3.3.4 GR5).
      *> A compiler that applies the directive before the IF directive
      *> lets the reference through and shows NOT RAISED.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       >>IF 1 = 2
       >>REF-MOD-ZERO-LENGTH ON
       >>END-IF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMZLFP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "HELLO".
       01 Y PIC X(5) VALUE "-----".
       01 L PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       REF-MOD SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       REF-MOD-P.
           DISPLAY "RAISED".
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE X (3:L) TO Y.
           DISPLAY "NOT RAISED".
           STOP RUN.
