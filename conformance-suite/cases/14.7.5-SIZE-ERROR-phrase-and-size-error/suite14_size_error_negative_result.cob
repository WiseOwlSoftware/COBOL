      *>--- conformance-case
      *> id: suite14_size_error_negative_result
      *> rules: [GR-14.7.5-3, 2014-GR-14.7.4-3, 2002-GR-14.6.4-3,
      *>    1985-GR-VI.6.4.2-3, GR-14.7.5-L2.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.7.4 GR3: "the result of an arithmetic statement is
      *> further from zero than permitted for the associated resultant
      *> data item"
      *> -105 is further from zero than a PIC S99 item permits, so the
      *> size error condition exists and the item keeps -5. -99 is
      *> permitted and is stored. A test of the upper bound alone stores
      *> -05 as a truncated -105 or reports nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WV1PJ8C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S99 VALUE -5.
       01 E PIC -99.
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT 100 FROM R
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-SUBTRACT
           MOVE R TO E
           DISPLAY E
           SUBTRACT 94 FROM R
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-SUBTRACT
           MOVE R TO E
           DISPLAY E
           STOP RUN.
