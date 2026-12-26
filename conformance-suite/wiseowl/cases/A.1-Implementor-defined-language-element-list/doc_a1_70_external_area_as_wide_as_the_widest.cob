      *>--- conformance-case
      *> id: doc_a1_70_external_area_as_wide_as_the_widest
      *> rules: [DOC-A.1-70]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.8.4.3: two descriptions of one external record that
      *> differ in size set EC-EXTERNAL-FORMAT-CONFLICT. With checking
      *> off the choice of docs/conformance section 3,
      *> D-FATAL-UNCHECKED, holds: the CALL proceeds, each element
      *> sees the one area through its own description, and the area is
      *> as wide as the widest. WIDE adds N, initially zero as WIDE
      *> describes it, and leaves the four positions of NARROW alone.
      *> BIG is described first by the wider element: nothing changes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NARROW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SH IS EXTERNAL.
          05 A PIC X(4).
       01 BIG IS EXTERNAL.
          05 B PIC X(6).
       PROCEDURE DIVISION.
           MOVE "GOOD" TO A
           MOVE "SIXSIX" TO B
           CALL "WIDE"
           DISPLAY "NARROW [" A "]"
           MOVE "HEAD" TO A
           CALL "WIDE"
           DISPLAY "NARROW [" SH "]"
           STOP RUN.
       END PROGRAM NARROW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WIDE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SH IS EXTERNAL.
          05 A PIC X(8).
          05 N PIC 9(4).
       01 BIG IS EXTERNAL.
          05 B PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY "WIDE [" A "] " N " [" BIG "]"
           MOVE "BADBADBA" TO A
           ADD 7 TO N
           GOBACK.
       END PROGRAM WIDE.
