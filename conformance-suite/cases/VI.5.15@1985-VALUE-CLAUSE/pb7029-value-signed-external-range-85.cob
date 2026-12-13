      *>--- conformance-case
      *> id: pb7029-value-signed-external-range-85
      *> rules: [1985-SR-VI.5.15.3-2, 1985-SR-VI.5.15.3-4, 1985-GR-VI.5.15.5-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.3 SR2, "A signed numeric literal must have associated with it a signed numeric
      *> PICTURE character-string"; SR4, "The VALUE clause must not be specified in any entry which is
      *> part of the description or redefinition of an external data record. The VALUE clause may be
      *> specified for condition-name entries associated with such data description entries";
      *> §1985:VI.5.15.5 GR2, "Wherever the THRU phrase is used, literal-2 must be less than literal-3".
      *> V-REC gives each signed item a signed literal (-5, +7, -1.5) and an unsigned item an unsigned
      *> one; EXT-REC is an external record whose items carry no VALUE clause, and whose condition-names
      *> do (EXT-HIT "ABC"; EXT-IN 10 THRU 20, the lower literal below the upper).
      *> Expected: the signed items equal their literals ("V-NEG OK", "V-POS OK", "V-DEC OK") and the
      *> unsigned one is 8 ("V-UNS OK"); after "ABC" moves to EXT-X EXT-HIT is true; with 10 and 20 in
      *> EXT-N (the ends) and 15 EXT-IN is true, with 9 and 21 it is false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSIGNEXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V-REC.
           05  V-NEG PIC S99 VALUE -5.
           05  V-POS PIC S99 VALUE +7.
           05  V-UNS PIC 99 VALUE 8.
           05  V-DEC PIC S9V9 VALUE -1.5.
       01  EXT-REC IS EXTERNAL.
           05  EXT-X PIC X(3).
               88  EXT-HIT VALUE "ABC".
           05  EXT-N PIC 99.
               88  EXT-IN VALUES ARE 10 THRU 20.
       PROCEDURE DIVISION.
       P1.
           IF V-NEG = -5 DISPLAY "V-NEG OK" ELSE DISPLAY "V-NEG BAD".
           IF V-POS = 7 DISPLAY "V-POS OK" ELSE DISPLAY "V-POS BAD".
           IF V-UNS = 8 DISPLAY "V-UNS OK" ELSE DISPLAY "V-UNS BAD".
           IF V-DEC = -1.5 DISPLAY "V-DEC OK" ELSE DISPLAY "V-DEC BAD".
           MOVE "ABC" TO EXT-X.
           IF EXT-HIT
               DISPLAY "EXT-HIT TRUE"
           ELSE
               DISPLAY "EXT-HIT FALSE".
           MOVE 10 TO EXT-N.
           IF EXT-IN DISPLAY "10 IN" ELSE DISPLAY "10 OUT".
           MOVE 15 TO EXT-N.
           IF EXT-IN DISPLAY "15 IN" ELSE DISPLAY "15 OUT".
           MOVE 20 TO EXT-N.
           IF EXT-IN DISPLAY "20 IN" ELSE DISPLAY "20 OUT".
           MOVE 9 TO EXT-N.
           IF EXT-IN DISPLAY "9 IN" ELSE DISPLAY "9 OUT".
           MOVE 21 TO EXT-N.
           IF EXT-IN DISPLAY "21 IN" ELSE DISPLAY "21 OUT".
           STOP RUN.
