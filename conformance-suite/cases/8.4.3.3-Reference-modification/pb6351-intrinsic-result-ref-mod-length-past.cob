      *>--- conformance-case
      *> id: pb6351-intrinsic-result-ref-mod-length-past
      *> rules: [GR-8.4.3.3.4-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6351. ISO 8.4.3.3.4 GR5c: "The sum of
      *> leftmost-position and length minus the value one shall be less
      *> than or equal to the number of positions in the data item
      *> referenced by identifier-1" (cite.py OK; 2002 and 2014 8.4.2.3.3
      *> GR5c, 1985 IV.4.3.8.4.4 GR4b). FUNCTION CURRENT-DATE returns 21
      *> character positions (15.21.1), so (1:22) runs past them and is
      *> refused while checking is off (COBOL2670).
      *> WHY THE LEG FAILS. A reference modifier applied to an intrinsic
      *> function result without the literal range screen accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6351LP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X(22).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CURRENT-DATE (1:22) TO B.
           STOP RUN.
