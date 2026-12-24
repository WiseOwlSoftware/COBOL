      *>--- conformance-case
      *> id: suite14_unstring_shared_storage
      *> rules: [GR-14.9.48.4-18, 2014-GR-14.9.44.3-18]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> An UNSTRING statement one of whose operands occupies the same
      *> storage as another is a legal statement whose result is
      *> undefined (§2014:14.9.44.3 GR18, §2023:14.9.48.4 GR18).
      *> The result is not shown. After each statement the program gives
      *> its items new values, and an ordinary UNSTRING of the same items
      *> has the result its rules define.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14UNSH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S.
           05  S1 PIC X(4) VALUE "AAA,".
           05  S2 PIC X(4) VALUE "BB,C".
       01  A      PIC X(4) VALUE SPACES.
       01  B      PIC X(4) VALUE SPACES.
       01  P      PIC 9(2) VALUE 1.
       01  PX     REDEFINES P PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           UNSTRING S DELIMITED BY "," INTO S2 A
           END-UNSTRING.
           MOVE "DD,EE,FF" TO S.
           UNSTRING S DELIMITED BY "," INTO A B
           END-UNSTRING.
           DISPLAY "[" A "][" B "]".
           MOVE 1 TO P.
           UNSTRING S DELIMITED BY "," INTO PX WITH POINTER P
           END-UNSTRING.
           MOVE 4 TO P.
           UNSTRING S DELIMITED BY "," INTO A WITH POINTER P
           END-UNSTRING.
           IF P = 7
               DISPLAY "[" A "] NEXT 7"
           ELSE
               DISPLAY "POINTER WRONG"
           END-IF.
           STOP RUN.
