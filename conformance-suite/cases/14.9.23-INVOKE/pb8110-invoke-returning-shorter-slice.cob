*>--- conformance-case
*> id: pb8110-invoke-returning-shorter-slice
*> rules: [2002-SR-14.7.2.1-p1, 2014-SR-14.8.2.1-p1, 2014-SR-14.9.22.2-5, SR-14.9.23.3-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb8110_returning_into_slice
*> source-format: free
*>---
      *> kb/Work PB8110 - REFUSED: an INVOKE whose RETURNING item is a slice shorter than the group the method returns.
      *> 14.8.3.2: opposite an alphanumeric group "the receiving operand shall be of the same length as the sending
      *> operand" (cite.py --check "§2023:14.8.3.2" -> OK; the same sentence is §2002:14.7.2.1 and §2014:14.8.2.1).
      *> The receiving operand is the slice Y(1:2): "Reference modification creates a unique data item that is a subset of
      *> the data item referenced by identifier-1" (OK §2023:8.4.3.3.4 GR5), 2 characters here, and the returned group
      *> has 4. The control with slices of the group's length is pb8110_returning_into_slice.
      *> Accepted, the program would print "reCD": the result cut without a word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8110C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C8110C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C8110C.
       01 Y PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE C8110C "NEW" RETURNING O
           INVOKE O "GET4" RETURNING Y(1:2) *> <<
           DISPLAY Y
           STOP RUN.
       END PROGRAM P8110C.

       IDENTIFICATION DIVISION.
       CLASS-ID. C8110C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GET4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE "ret4" TO L.
       END METHOD GET4.
       END OBJECT.
       END CLASS C8110C.
