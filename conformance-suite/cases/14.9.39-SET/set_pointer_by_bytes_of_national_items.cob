      *>--- conformance-case
      *> id: set_pointer_by_bytes_of_national_items
      *> rules: [GR-14.9.39.4-20, 2014-GR-14.9.35.3-20,
      *>    2002-GR-14.8.35.3-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR20 (§2014:14.9.35.3 GR20, §2002:14.8.35.3
      *> GR17): the address is incremented or decremented "by the number
      *> of bytes specified by arithmetic-expression-3". The elements
      *> are national, so the bytes of one are not its character
      *> positions. Up by the bytes of one element P is the address of
      *> the second, down by as many it is that of the first again.
      *> Fails if the amount counts character positions or elements.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 NE PIC N OCCURS 9.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS OF NE (1)
           SET Q TO ADDRESS OF NE (2)
           SET P UP BY FUNCTION BYTE-LENGTH (NE (1))
           IF P = Q
               DISPLAY "SECOND"
           ELSE
               DISPLAY "NOT THE SECOND"
           END-IF
           SET Q TO ADDRESS OF NE (1)
           SET P DOWN BY FUNCTION BYTE-LENGTH (NE (1))
           IF P = Q
               DISPLAY "FIRST"
           ELSE
               DISPLAY "NOT THE FIRST"
           END-IF
           STOP RUN.
