      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5476-function-length-numeric-at-85
      *> rules: [SR-8.8.4.4.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5476 - the edition half of pb5476_function_length_numeric_2002. §1985:VI.6.3.1.2 GR5: "If identifier-1 is a
      *> function-identifier, it must reference an alphanumeric function". LENGTH is an integer function, and the binder
      *> folds FUNCTION LENGTH (X5) to a constant: the folded value is still a function-identifier operand.
      *> Expected: COBOL6918 at 85; from 2002 the program compiles (§2023:8.8.4.4.3 SR8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5476N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X5 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       P1.
           IF FUNCTION LENGTH (X5) IS NUMERIC
               DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: pb5476-odo-function-length-numeric-at-85
      *> rules: [SR-8.8.4.4.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5476 review R1-1 - the variable-length-group lowering of FUNCTION LENGTH. §1985:VI.6.3.1.2 GR5: "If identifier-1 is a
      *> function-identifier, it must reference an alphanumeric function". LENGTH of an OCCURS DEPENDING ON group is a
      *> function-identifier too. Expected: COBOL6918 at 85; from 2002 the program compiles (§2023:8.8.4.4.3 SR8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5476O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  VG.
           05  E PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       P1.
           IF FUNCTION LENGTH (VG) IS NUMERIC
               DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: pb5476_function_length_numeric_2002
      *> rules: [SR-8.8.4.4.3-8]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5476 - the positive half of pb5476-function-length-numeric-at-85.
      *> §2023:8.8.4.4.3 SR8: "If the NUMERIC phrase is specified, identifier-1 shall reference
      *> a data item whose usage is display or national or whose category is numeric." LENGTH is an
      *> integer function, whose result is category numeric, and the value 5 is all digits: T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5476P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X5 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       P1.
           IF FUNCTION LENGTH (X5) IS NUMERIC
               DISPLAY "T" ELSE DISPLAY "F".
           GOBACK.
       END PROGRAM PB5476P.
      *>--- test
      *> id: pb5476_odo_function_length_numeric_2002
      *> rules: [SR-8.8.4.4.3-8]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5476 review R1-1 - the positive half of pb5476-odo-function-length-numeric-at-85.
      *> §2023:8.8.4.4.3 SR8: "If the NUMERIC phrase is specified, identifier-1 shall reference
      *> a data item whose usage is display or national or whose category is numeric." LENGTH of the
      *> variable-length group is an integer function (category numeric), value 3: T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5476Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  VG.
           05  E PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       P1.
           IF FUNCTION LENGTH (VG) IS NUMERIC
               DISPLAY "T" ELSE DISPLAY "F".
           GOBACK.
       END PROGRAM PB5476Q.
