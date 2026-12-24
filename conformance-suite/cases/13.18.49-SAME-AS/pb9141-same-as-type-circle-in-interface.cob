*>--- conformance-case
*> id: pb9141-same-as-type-circle-in-interface
*> rules: [SR-13.18.49.3-4, 2014-SR-13.18.49.2-4]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 13.18.49.3 SR4 (2002: 13.16.47.2, 2014: 13.18.49.2):
      *> "The description of data-name-1, including its subordinate data
      *> items, shall not contain a TYPE clause that references the record
      *> to which this entry is subordinate." A names N, whose TYPE clause
      *> names T, the record A is subordinate to. The method of the
      *> interface names N in its procedure division header, so the
      *> description is asked for before the division is complete.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB9141I.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T TYPEDEF.
          05 A SAME AS N.
          05 B PIC 9(3).
       01 N TYPE T.
       PROCEDURE DIVISION USING N.
       END METHOD GETX.
       END INTERFACE PB9141I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9141M.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "UNREACHABLE"
           STOP RUN.
       END PROGRAM PB9141M.
