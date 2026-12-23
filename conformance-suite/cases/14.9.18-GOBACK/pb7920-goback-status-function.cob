      *>--- conformance-case
      *> id: pb7920-goback-status-function
      *> rules: [SR-14.9.18.3-6, GR-15.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.18.3 SR6: "Identifier-1 shall reference an
      *> integer data item or a data item with usage display or usage
      *> national." FUNCTION INTEGER references an integer data item
      *> (§2023:15.2). The status is 0, the integer part of 0.5, so
      *> the run unit ends normally after the line prints.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920GB.
       PROCEDURE DIVISION.
           DISPLAY "GOING BACK"
           GOBACK WITH NORMAL STATUS FUNCTION INTEGER(0.5).
