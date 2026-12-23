      *>--- conformance-case
      *> id: 2002-SR-14_8_21_2-2
      *> rules: [2002-SR-14.8.21.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR2: "Identifier-3, ... , identifier-n shall
      *> reference an elementary item described implicitly or
      *> explicitly as usage display or national." The operands are
      *> identifiers of both usages: alphanumeric and unsigned
      *> numeric items of usage display, and national items. ABABA
      *> holds 3 As and one character precedes its first B; 1212
      *> holds the numeric item's 1 twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPIDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XS PIC X(5) VALUE "ABABA".
       01 XA PIC X VALUE "A".
       01 XB PIC X VALUE "B".
       01 DS PIC X(4) VALUE "1212".
       01 D1 PIC 9 VALUE 1.
       01 NS PIC N(5) VALUE N"ABABA".
       01 NA PIC N(1) VALUE N"A".
       01 NB PIC N(1) USAGE NATIONAL VALUE N"B".
       01 C1 PIC 9 VALUE 0.
       01 C2 PIC 9 VALUE 0.
       01 C3 PIC 9 VALUE 0.
       01 C4 PIC 9 VALUE 0.
       01 C5 PIC 9 VALUE 0.
       01 E1 PIC X.
       01 E2 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT XS TALLYING C1 FOR ALL XA
           INSPECT XS TALLYING C2 FOR CHARACTERS BEFORE INITIAL XB
           MOVE C1 TO E1
           MOVE C2 TO E2
           DISPLAY "DISPLAY " E1 " " E2
           INSPECT DS TALLYING C3 FOR ALL D1
           MOVE C3 TO E1
           DISPLAY "NUMERIC " E1
           INSPECT NS TALLYING C4 FOR ALL NA
           INSPECT NS TALLYING C5 FOR CHARACTERS BEFORE INITIAL NB
           MOVE C4 TO E1
           MOVE C5 TO E2
           DISPLAY "NATIONAL " E1 " " E2
           INSPECT XS REPLACING ALL XA BY XB
           DISPLAY XS
           STOP RUN.
