      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-22
      *> rules: [2002-GR-14.8.26.3-22, GR-14.9.27.4-23,
      *>    2014-GR-14.9.26.3-22, 2002-GR-14.8.26.3-21,
      *>    GR-14.9.27.4-22]
      *> accept: {from: 2002}
      *> requires: [A.4.7, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.3 GR22: "The SHARING phrase overrides any
      *> SHARING clause in the file control entry of file-name-1. If
      *> there is no SHARING phrase on the OPEN statement, then file
      *> sharing is completely specified in the file control entry."
      *> The results are those of §2002:14.8.26.3 table 20. FA and FB
      *> have the clause SHARING WITH NO OTHER and are opened
      *> together with SHARING WITH ALL OTHER phrases: status 00
      *> each, which their clauses alone would forbid. FC and FE have
      *> the clause SHARING WITH ALL OTHER and no phrase: 00 each. FC
      *> opened with the phrase SHARING WITH NO OTHER then keeps FE
      *> out, status 61 (§2002:9.1.12). FA opened without a phrase
      *> has its clause's SHARING WITH NO OTHER, and keeps FE out
      *> too. The USE procedure of FE resumes after its OPEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNSHR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEED ASSIGN TO "opnshr.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FA ASSIGN TO "opnshr.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH NO OTHER
               FILE STATUS IS FA-ST.
           SELECT FB ASSIGN TO "opnshr.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH NO OTHER
               FILE STATUS IS FB-ST.
           SELECT FC ASSIGN TO "opnshr.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FC-ST.
           SELECT FE ASSIGN TO "opnshr.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FE-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SEED.
       01 SEED-R PIC X(4).
       FD FA.
       01 FA-R PIC X(4).
       FD FB.
       01 FB-R PIC X(4).
       FD FC.
       01 FC-R PIC X(4).
       FD FE.
       01 FE-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FA-ST PIC XX.
       01 FB-ST PIC XX.
       01 FC-ST PIC XX.
       01 FE-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FE.
       E-1-P.
           DISPLAY "  FE KEPT OUT " FE-ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT SEED
           MOVE "DATA" TO SEED-R
           WRITE SEED-R
           CLOSE SEED
           OPEN INPUT SHARING WITH ALL OTHER FA
           OPEN INPUT SHARING WITH ALL OTHER FB
           DISPLAY "PHRASE ALL OVER CLAUSE NO " FA-ST " " FB-ST
           CLOSE FA FB
           OPEN INPUT FC
           OPEN INPUT FE
           DISPLAY "CLAUSE ALL ALONE " FC-ST " " FE-ST
           CLOSE FC FE
           OPEN INPUT SHARING WITH NO OTHER FC
           DISPLAY "PHRASE NO OVER CLAUSE ALL " FC-ST
           OPEN INPUT FE
           DISPLAY "END OF PHRASE NO"
           CLOSE FC
           OPEN INPUT FA
           DISPLAY "CLAUSE NO ALONE " FA-ST
           OPEN INPUT FE
           DISPLAY "END OF CLAUSE NO"
           CLOSE FA
           STOP RUN.
