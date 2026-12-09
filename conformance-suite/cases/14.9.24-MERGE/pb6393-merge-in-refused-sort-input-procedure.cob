*>--- conformance-case
*> id: pb6393-merge-in-refused-sort-input-procedure
*> rules: [SR-14.9.24.3-1]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6393. ISO 14.9.24.3 SR1: "A MERGE statement may appear anywhere in the procedure division except in ... an output
      *> procedure of another MERGE statement, or an input or output procedure of a file
      *> format SORT statement" (cite.py OK). The SORT below is refused (its KEY data-name NOTKEY is described in no record of SF,
      *> 14.9.40.3 SR6 a), COBOL1757), but its INPUT PROCEDURE IN-P is written and resolves, and the MERGE written in IN-P stands in an input
      *> procedure of a file SORT whatever else is wrong with the SORT. At COBOL-2023 the MERGE there is a removal (Annex E.2
      *> item 20): COBOL1572. Fails if the placement rule reads only the SORT statements the binder accepted, which is how this
      *> MERGE drew no report while the RELEASE rules already counted the refused SORT's procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6393M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6393sf.tmp".
           SELECT MF ASSIGN TO "pb6393mf.tmp".
           SELECT I1 ASSIGN TO "pb6393i1.txt" ORGANIZATION LINE SEQUENTIAL.
           SELECT I2 ASSIGN TO "pb6393i2.txt" ORGANIZATION LINE SEQUENTIAL.
           SELECT O1 ASSIGN TO "pb6393o1.txt" ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR PIC X(10).
       SD MF.
       01 MR PIC X(10).
       FD I1.
       01 I1R PIC X(10).
       FD I2.
       01 I2R PIC X(10).
       FD O1.
       01 O1R PIC X(10).
       WORKING-STORAGE SECTION.
       01 NOTKEY PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SF ON ASCENDING KEY NOTKEY INPUT PROCEDURE IS IN-P GIVING O1.
           STOP RUN.
       IN-P.
           MERGE MF ON ASCENDING KEY MR USING I1 I2 GIVING O1.
