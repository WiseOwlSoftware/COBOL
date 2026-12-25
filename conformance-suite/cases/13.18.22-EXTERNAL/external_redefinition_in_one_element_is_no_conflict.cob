      *>--- conformance-case
      *> id: external_redefinition_in_one_element_is_no_conflict
      *> rules: [GR-13.18.22.4-6]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.4 GR6: "A source element that describes an
      *> external record that is not strongly typed may contain a data
      *> description entry including the REDEFINES clause that redefines
      *> the complete external record, and this complete redefinition
      *> need not occur identically in other source elements in the run
      *> unit." The checking of EC-EXTERNAL-FORMAT-CONFLICT is on in all
      *> elements.
      *> XRDM and XRDA describe the external record XRDREC alike, and
      *> only XRDA redefines it: the CALL is successful and XRDA shows
      *> the record through its redefinition. XRDB describes the record
      *> with another number of bytes ("the records shall define the
      *> same number of bytes"): the condition exists for its CALL.
      *> XRDC describes the record under another data-name with AS
      *> "XRDREC": "each name that is externalized to the operating
      *> environment for the record description entries shall be the
      *> same", and no conflict exists.
      *> Fails if the redefinition that XRDM lacks is taken for a
      *> conflict, or if no conflict is ever found.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XRDM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XRDREC EXTERNAL.
           05  XA PIC X(2).
           05  XB PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO XRDREC
           CALL "XRDA"
               ON EXCEPTION
                   DISPLAY "A CONFLICT"
               NOT ON EXCEPTION DISPLAY "A CALLED"
           END-CALL
           CALL "XRDB"
               ON EXCEPTION
                   DISPLAY "B " FUNCTION EXCEPTION-STATUS (1:27)
               NOT ON EXCEPTION DISPLAY "B CALLED"
           END-CALL
           CALL "XRDC"
               ON EXCEPTION
                   DISPLAY "C CONFLICT"
               NOT ON EXCEPTION DISPLAY "C CALLED"
           END-CALL
           STOP RUN.
       END PROGRAM XRDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XRDA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XRDREC EXTERNAL.
           05  XA PIC X(2).
           05  XB PIC X(2).
       01  XRDRED REDEFINES XRDREC.
           05  Y1 PIC X.
           05  Y2 PIC X(3).
       PROCEDURE DIVISION.
       A-P.
           DISPLAY "A " Y1 " " Y2
           GOBACK.
       END PROGRAM XRDA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XRDB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XRDREC EXTERNAL.
           05  XA PIC X(2).
           05  XB PIC X(3).
       PROCEDURE DIVISION.
       B-P.
           DISPLAY "B RUNS"
           GOBACK.
       END PROGRAM XRDB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XRDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OWN-NAME EXTERNAL AS "XRDREC".
           05  ZA PIC X(3).
           05  ZB PIC X.
       PROCEDURE DIVISION.
       C-P.
           DISPLAY "C " ZA " " ZB
           GOBACK.
       END PROGRAM XRDC.
