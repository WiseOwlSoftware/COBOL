      *>--- conformance-case
      *> id: pb5200_use_mode_of_refused_open_41
      *> rules: [GR-14.9.49.4-6]
      *> accept: {from: 85}
      *> requires: [A.3-32, A.3-34, A.3-36]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5200 -- an OPEN refused with I-O status 41 (the file connector is already open) is still an OPEN
      *> attempted in ITS mode, and the file is still open in the mode it was opened in: §2023:14.9.49.4 GR6 b)-e) apply
      *> a mode's procedure to a file "open in the <mode> mode or in the process of being opened in the <mode> mode"
      *> (§1985:VII.4.6.4 GR5 b)-e)), so both procedures qualify and the text orders neither. kb/Work PB5878 settles the
      *> order by CLAUDE.md rule 1 (GnuCOBOL's; docs/conformance determination D-USE-OPEN-MODE-BOTH): the procedure of the
      *> mode the file IS open in runs. pb5878_use_both_modes_open_mode_runs is the case of that order between two
      *> open modes; this one keeps every mode declared.
      *> DERIVATION -- every expected line follows from the rules and the determination, nothing from the compiler:
      *>  - OPEN OUTPUT of an absent file creates it (§2023:14.9.27.4 Table 18, OUTPUT row): status 00, no procedure.
      *>    WRITE 00, CLOSE 00. OPEN INPUT of the file now present: 00, no procedure.
      *>  - Each further OPEN names a file connector that is open: unsuccessful, status 41 (§2023:14.9.27.4 GR2,
      *>    §2023:9.1.13.7 GR1), the file unaffected and still open in the input mode (§2023:14.9.27.4 GR25). The
      *>    INPUT procedure, of the mode the file is open in, runs after the status is set, for each of the three.
      *>  - READ of the still-open input file is successful (status 00), no procedure; CLOSE 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5200B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "pb5200b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FB.
       01  BR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UI SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       UI-P.
           DISPLAY "USE INPUT " ST.
       UO SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       UO-P.
           DISPLAY "USE OUTPUT " ST.
       UE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       UE-P.
           DISPLAY "USE EXTEND " ST.
       UX SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       UX-P.
           DISPLAY "USE I-O " ST.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT FB.
           MOVE "ABCD" TO BR.
           WRITE BR.
           CLOSE FB.
           OPEN INPUT FB.
           DISPLAY "OPEN INPUT " ST.
           OPEN OUTPUT FB.
           DISPLAY "OPEN OUTPUT WHILE OPEN " ST.
           OPEN EXTEND FB.
           DISPLAY "OPEN EXTEND WHILE OPEN " ST.
           OPEN I-O FB.
           DISPLAY "OPEN I-O WHILE OPEN " ST.
           READ FB.
           DISPLAY "READ " ST.
           CLOSE FB.
           DISPLAY "CLOSE " ST.
           STOP RUN.
