      *>--- conformance-case
      *> id: suite85_code_set_and_the_native_medium
      *> rules: [1985-GR-VII.3.4.4-2]
      *> accept: [85]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.4.4 GR2: "If the CODE-SET clause is not
      *> specified, the native character set is assumed for data on
      *> the external media." N and C are written with the same
      *> characters, C under OTHER-SET, in which A and B do not
      *> have their native codes. BC reads the file of C without
      *> the clause and does not see AB. CN reads the file of N
      *> with the clause and does not see AB either, so N holds the
      *> native codes. A compiler that takes the code set of C for
      *> a file without the clause prints SAME.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85CSN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET OTHER-SET IS SUITE-CODE-NAME.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT N ASSIGN TO "s85csn1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT CN ASSIGN TO "s85csn1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT C ASSIGN TO "s85csn2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT BC ASSIGN TO "s85csn2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  N.
       01  N-REC PIC X(2).
       FD  CN CODE-SET IS OTHER-SET.
       01  CN-REC PIC X(2).
       FD  C CODE-SET IS OTHER-SET.
       01  C-REC PIC X(2).
       FD  BC.
       01  BC-REC PIC X(2).
       WORKING-STORAGE SECTION.
       01  W-REC PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT N C.
           MOVE "AB" TO N-REC C-REC.
           WRITE N-REC.
           WRITE C-REC.
           CLOSE N C.
           OPEN INPUT N.
           READ N AT END DISPLAY "NO RECORD".
           MOVE N-REC TO W-REC.
           CLOSE N.
           DISPLAY "N " W-REC.
           OPEN INPUT BC.
           READ BC AT END DISPLAY "NO RECORD".
           IF BC-REC = "AB" DISPLAY "BC SAME"
               ELSE DISPLAY "BC OTHER CODES".
           CLOSE BC.
           OPEN INPUT CN.
           READ CN AT END DISPLAY "NO RECORD".
           IF CN-REC = "AB" DISPLAY "CN SAME"
               ELSE DISPLAY "CN OTHER CODES".
           CLOSE CN.
           STOP RUN.
