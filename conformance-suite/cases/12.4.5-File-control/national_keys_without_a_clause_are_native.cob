      *>--- conformance-case
      *> id: national_keys_without_a_clause_are_native
      *> rules: [2002-GR-12.3.4.3-6, 2014-GR-12.4.4.3-6, GR-12.4.5.3-6,
      *>    2002-GR-12.3.4.6.3-5, 2014-GR-12.4.4.6.3-5,
      *>    GR-12.4.5.7.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.3 GR6: "If no COLLATING SEQUENCE clause is
      *> specified": b) "the collating sequence for national record
      *> keys, both primary and alternate, is the native national
      *> collating sequence."
      *> Which order that is is the implementor's, and NN, which IS
      *> NATIVE, names it. The file N has no clause and the file C has
      *> COLLATING SEQUENCE FOR NATIONAL IS NN; both take the same six
      *> records. After each record, by the primary key and by the
      *> alternate one, the next record of the two files is the same.
      *> The program collating sequence begins with b, a, B: a compiler
      *> that takes it for the keys of N has another order, and so has
      *> one that takes the order of a locale.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NKEYNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NQ.
       SPECIAL-NAMES.
           ALPHABET NN FOR NATIONAL IS NATIVE
           ALPHABET NQ FOR NATIONAL IS N"b" N"a" N"B" N"1" N"-" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT N ASSIGN TO "NKEYNATN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS N-K
               ALTERNATE RECORD KEY IS N-A
               FILE STATUS IS ST.
           SELECT C ASSIGN TO "NKEYNATC.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS C-K
               ALTERNATE RECORD KEY IS C-A
               COLLATING SEQUENCE FOR NATIONAL IS NN
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD N.
       01 N-R.
          05 N-K PIC N(2).
          05 N-A PIC N(2).
       FD C.
       01 C-R.
          05 C-K PIC N(2).
          05 C-A PIC N(2).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 REC-NO PIC 9.
       01 DIFFERENT PIC 9.
       01 END-N PIC X.
       01 END-C PIC X.
       01 VALUES-OF-K.
          05 FILLER PIC N(2) VALUE N"b1".
          05 FILLER PIC N(2) VALUE N"A2".
          05 FILLER PIC N(2) VALUE N"13".
          05 FILLER PIC N(2) VALUE N"a4".
          05 FILLER PIC N(2) VALUE N"B5".
          05 FILLER PIC N(2) VALUE N"-6".
       01 FILLER REDEFINES VALUES-OF-K.
          05 V PIC N(2) OCCURS 6 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT N C
           PERFORM VARYING REC-NO FROM 1 BY 1 UNTIL REC-NO > 6
               MOVE V (REC-NO) TO N-K C-K
               MOVE V (7 - REC-NO) TO N-A C-A
               WRITE N-R INVALID KEY DISPLAY "WRITE N " ST END-WRITE
               WRITE C-R INVALID KEY DISPLAY "WRITE C " ST END-WRITE
           END-PERFORM
           CLOSE N C
           OPEN INPUT N C
           MOVE 0 TO DIFFERENT
           PERFORM VARYING REC-NO FROM 1 BY 1 UNTIL REC-NO > 6
               MOVE V (REC-NO) TO N-K C-K
               READ N KEY IS N-K INVALID KEY DISPLAY "READ N" END-READ
               READ C KEY IS C-K INVALID KEY DISPLAY "READ C" END-READ
               PERFORM NEXT-OF-BOTH
           END-PERFORM
           IF DIFFERENT = 0 DISPLAY "PRIMARY NATIVE"
           ELSE DISPLAY "PRIMARY ANOTHER" END-IF
           MOVE 0 TO DIFFERENT
           PERFORM VARYING REC-NO FROM 1 BY 1 UNTIL REC-NO > 6
               MOVE V (REC-NO) TO N-A C-A
               READ N KEY IS N-A INVALID KEY DISPLAY "READ N" END-READ
               READ C KEY IS C-A INVALID KEY DISPLAY "READ C" END-READ
               PERFORM NEXT-OF-BOTH
           END-PERFORM
           IF DIFFERENT = 0 DISPLAY "ALTERNATE NATIVE"
           ELSE DISPLAY "ALTERNATE ANOTHER" END-IF
           CLOSE N C
           STOP RUN.
       NEXT-OF-BOTH.
           MOVE "N" TO END-N END-C
           READ N NEXT AT END MOVE "Y" TO END-N END-READ
           READ C NEXT AT END MOVE "Y" TO END-C END-READ
           IF END-N NOT = END-C MOVE 1 TO DIFFERENT END-IF
           IF END-N = "N" AND END-C = "N" AND N-K NOT = C-K
               MOVE 1 TO DIFFERENT
           END-IF.
