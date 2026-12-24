      *>--- conformance-case
      *> id: suite14_write_file_function_length
      *> rules: [2014-GR-14.9.47.3-6, GR-14.9.51.4-8,
      *>    2002-GR-14.8.47.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.13]
      *> source-format: fixed
      *>---
      *> §2014:14.9.47.3 GR6 (§2002:14.8.47.3 GR5, §2023:14.9.51.4
      *> GR8): implicit-record-1 is treated, "when identifier-1
      *> references an intrinsic function, as though implicit-record-1
      *> were a record description entry subordinate to the file
      *> description entry having the same class, category, usage, and
      *> length as the returned value of the intrinsic function".
      *> The two values written have 3 and 6 characters. The file has
      *> records of 2 to 8 characters. H reads the same physical file
      *> and gives the size of each record in L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4226F33.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "w14wf3.dat".
           SELECT H ASSIGN TO "w14wf3.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS.
       01  F-R PIC X(8).
       FD  H RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS
           DEPENDING ON L.
       01  H-R PIC X(8).
       WORKING-STORAGE SECTION.
       01  L PIC 99.
       01  L-E PIC Z9.
       01  AT-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           WRITE FILE F FROM FUNCTION UPPER-CASE ("abc")
           WRITE FILE F FROM FUNCTION LOWER-CASE ("UVWXYZ")
           CLOSE F
           OPEN INPUT H
           PERFORM UNTIL AT-END = "Y"
               READ H
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       MOVE L TO L-E
                       DISPLAY L-E
                       IF L = 3 DISPLAY H-R (1:3)
                       END-IF
                       IF L = 6 DISPLAY H-R (1:6)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE H
           STOP RUN.
