*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5709-constant-length-alphanumeric-constant-subscript
*> rules: [2002-SR-13.9.2-3]
*> portable: unverified
*>---
      *> At 2002 a constant entry's LENGTH OF subscript is an ordinary one (8.4.1.2.2), so it names a data item, an
      *> index-name or a constant-name; an alphanumeric constant-name is no numeric operand (8.8.1) and is refused (kb/Work PB5709, review R1-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5709AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 KC CONSTANT AS "A".
       01 K CONSTANT AS LENGTH OF E (KC).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb5709-constant-length-function-undefined-name
*> rules: [2002-SR-13.9.2-3]
*> portable: unverified
*>---
      *> At 2002 a constant entry's LENGTH OF subscript is an ordinary one (8.4.1.2.2), so it names a data item, an
      *> index-name or a constant-name; a name inside a function argument is checked too (kb/Work PB5709, review R1-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5709FU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 K CONSTANT AS LENGTH OF E (FUNCTION MIN (NOSUCH 1)).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb5709-constant-length-undefined-subscript-name
*> rules: [2002-SR-13.9.2-3]
*> portable: unverified
*>---
      *> At 2002 a constant entry's LENGTH OF subscript is an ordinary one (8.4.1.2.2), so it names a data item, an
      *> index-name or a constant-name; NOSUCH names none and is refused (kb/Work PB5709, review R1-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5709UN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 K CONSTANT AS LENGTH OF E (NOSUCH).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb6174-constant-length-alphanumeric-function-argument
*> rules: [2002-SR-13.9.2-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> An alphanumeric constant-name is a legal argument of the integer function LENGTH (15.39.2 AR1), and the function's value
      *> is numeric, so it is a numeric operand of the subscript's arithmetic expression (8.8.1) wherever its argument is
      *> (kb/Work PB6174); the bare alphanumeric subscript operand stays refused (pb5709-constant-length-alphanumeric-constant-subscript).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6174FA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 KC CONSTANT AS "AB".
       01 K CONSTANT AS LENGTH OF E (FUNCTION LENGTH (KC)).
       PROCEDURE DIVISION.
           DISPLAY "K=" K
           GOBACK.
END PROGRAM PB6174FA.
*>--- test
*> id: pb6174-constant-length-alphanumeric-result-function
*> rules: [2002-SR-13.9.2-3]
*> portable: unverified
*>---
      *> At 2002 a constant entry's LENGTH OF subscript is an ordinary one (8.4.1.2.2), an arithmetic expression (8.8.1):
      *> FUNCTION UPPER-CASE returns an alphanumeric value, no numeric operand (8.8.1) (kb/Work PB6174, review R1-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6174N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 KC CONSTANT AS "AB".
       01 K CONSTANT AS LENGTH OF E (FUNCTION UPPER-CASE (KC)).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb6174-constant-length-integer-function-alphanumeric-argument
*> rules: [2002-SR-13.9.2-3]
*> portable: unverified
*>---
      *> At 2002 a constant entry's LENGTH OF subscript is an ordinary one (8.4.1.2.2), an arithmetic expression (8.8.1):
      *> an alphanumeric constant-name is no argument of FUNCTION INTEGER (class numeric, 15.34.2 AR1) (kb/Work PB6174, review R1-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6174N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 KC CONSTANT AS "AB".
       01 K CONSTANT AS LENGTH OF E (FUNCTION INTEGER (KC)).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb6174-constant-length-max-function-alphanumeric-argument
*> rules: [2002-SR-13.9.2-3]
*> portable: unverified
*>---
      *> At 2002 a constant entry's LENGTH OF subscript is an ordinary one (8.4.1.2.2), an arithmetic expression (8.8.1):
      *> FUNCTION MAX of an alphanumeric constant-name returns an alphanumeric value, no numeric operand (8.8.1) (kb/Work PB6174, review R1-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6174N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 KC CONSTANT AS "AB".
       01 K CONSTANT AS LENGTH OF E (FUNCTION MAX (KC)).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb5709-constant-length-nonliteral-subscript
*> rules: [2002-SR-13.9.2-3, 2002-GR-13.9.3-5, 2002-GR-13.9.3-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> The 2002 twin of 13.10-Constant/pb1232-constant-length-noninteger-subscript (kb/Work PB1232, PB5709). The 2002
      *> constant entry has no literal-subscript rule (13.9.2 SR3 allows only qualification), so a subscript is an ordinary
      *> one (8.4.1.2.2): an arithmetic expression, with no syntax rule on its class (a non-integer value is a run-time
      *> condition, GR1b). The length never depends on the subscript (13.9.3 GR5/GR6), so the entry is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5709NL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 2.
       01 KD CONSTANT AS 1.5.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 K1 CONSTANT AS LENGTH OF E (KD).
       01 K2 CONSTANT AS LENGTH OF E (FUNCTION MIN (I J)).
       PROCEDURE DIVISION.
           DISPLAY "K1=" K1 " K2=" K2
           GOBACK.
END PROGRAM PB5709NL.
