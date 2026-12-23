      *>--- conformance-case
      *> id: pb7920-stop-status-function
      *> rules: [SR-14.9.42.3-2, GR-15.2-p1, 2014-SR-14.9.38.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.42.3 SR2 (§2014:14.9.38.2 SR2,
      *> §2002:14.8.38.2 SR2): "Identifier-1 shall reference an
      *> integer data item or a data item with usage display or usage
      *> national." FUNCTION INTEGER references an integer data item
      *> (§2023:15.2). The status is 0, the integer part of 0.5, so
      *> the run unit ends normally after the line prints.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920ST.
       PROCEDURE DIVISION.
           DISPLAY "STOPPING"
           STOP RUN WITH NORMAL STATUS FUNCTION INTEGER(0.5).
