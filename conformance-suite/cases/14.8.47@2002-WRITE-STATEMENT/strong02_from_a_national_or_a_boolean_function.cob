      *>--- conformance-case
      *> id: strong02_from_a_national_or_a_boolean_function
      *> rules: [2002-SR-14.8.30.2-2, 2002-SR-14.8.33.2-9,
      *>    2002-SR-14.8.47.2-4, 2002-SR-14.8.47.2-10,
      *>    2002-SR-14.8.47.2-11]
      *> accept: [2002]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.2 SR9: "If identifier-1 references an intrinsic
      *> function and the FILE phrase is not specified, identifier-1
      *> shall reference an alphanumeric, boolean, or national
      *> function." §2002:14.8.47.2 SR11 is the same for WRITE, SR10
      *> allows an alphanumeric or a national function with the FILE
      *> phrase, SR4 of WRITE and §2002:14.8.30.2 SR2 (RELEASE) "an
      *> alphanumeric, or national function".
      *> Here the function is of class national in a WRITE, a WRITE
      *> FILE, a REWRITE and a RELEASE, and of class boolean in a
      *> REWRITE; each record is read back. A compiler that allows an
      *> alphanumeric function only refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02FNF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT N-FILE ASSIGN TO "s02fnfn.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B-FILE ASSIGN TO "s02fnfb.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S-FILE ASSIGN TO "s02fnfs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  N-FILE.
       01  N-REC PIC N(3).
       FD  B-FILE.
       01  B-REC PIC 1(8).
       SD  S-FILE.
       01  S-REC GROUP-USAGE IS NATIONAL.
           05  S-K PIC 9.
           05  S-T PIC N(2).
       WORKING-STORAGE SECTION.
       01  AN PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT N-FILE
           WRITE N-REC FROM FUNCTION NATIONAL-OF (AN)
           WRITE FILE N-FILE FROM FUNCTION NATIONAL-OF ("DEF")
           CLOSE N-FILE
           OPEN I-O N-FILE
           READ N-FILE
           IF N-REC = N"ABC"
               DISPLAY "WRITE NATIONAL"
           END-IF
           READ N-FILE
           IF N-REC = N"DEF"
               DISPLAY "WRITE FILE NATIONAL"
           END-IF
           REWRITE N-REC FROM FUNCTION NATIONAL-OF ("XYZ")
           CLOSE N-FILE
           OPEN INPUT N-FILE
           READ N-FILE
           READ N-FILE
           IF N-REC = N"XYZ"
               DISPLAY "REWRITE NATIONAL"
           END-IF
           CLOSE N-FILE
           OPEN OUTPUT B-FILE
           MOVE B"11111111" TO B-REC
           WRITE B-REC
           CLOSE B-FILE
           OPEN I-O B-FILE
           READ B-FILE
           REWRITE B-REC FROM FUNCTION BOOLEAN-OF-INTEGER (5 8)
           CLOSE B-FILE
           OPEN INPUT B-FILE
           READ B-FILE
           IF B-REC = B"00000101"
               DISPLAY "REWRITE BOOLEAN"
           END-IF
           CLOSE B-FILE
           SORT S-FILE ON ASCENDING KEY S-K
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       IN-P.
           RELEASE S-REC FROM FUNCTION NATIONAL-OF ("1BC").
       OUT-P.
           RETURN S-FILE
               AT END DISPLAY "NO RECORD"
               NOT AT END
                   IF S-REC = N"1BC"
                       DISPLAY "RELEASE NATIONAL"
                   END-IF
           END-RETURN.
