*>--- conformance-case
*> id: pb8110-invoke-returning-elementary-into-slice
*> rules: [2002-SR-14.7.2.2-p2, 2014-SR-14.8.2.2-p2, 2014-SR-14.9.22.2-5, SR-14.9.23.3-5]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB8110 - REFUSED: an INVOKE of a method that returns PIC X(4) with a slice of four characters as its RETURNING item.
      *> 14.8.3.3: "the receiving operand shall have the same ALIGN, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED,
      *> PICTURE, SIGN, and USAGE clauses" (cite.py --check "§2023:14.8.3.3" -> OK; §2002:14.7.2.2 and §2014:14.8.2.2
      *> ask the PICTURE clause too). 8.4.3.3.4 GR5 and GR6 give the slice Y(1:4) its class, category, usage and length and
      *> no PICTURE clause (docs/conformance D-RM1, decision PB3098, the reading a reference-modified argument has), so an
      *> elementary returning item never conforms to it. The control, a group returning item, is pb8110_returning_into_slice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8110E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C8110E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C8110E.
       01 Y PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE C8110E "NEW" RETURNING O
           INVOKE O "GET4" RETURNING Y(1:4)
           DISPLAY Y
           STOP RUN.
       END PROGRAM P8110E.

       IDENTIFICATION DIVISION.
       CLASS-ID. C8110E INHERITS FROM BASE.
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
       01 L PIC X(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE "ret4" TO L.
       END METHOD GET4.
       END OBJECT.
       END CLASS C8110E.
