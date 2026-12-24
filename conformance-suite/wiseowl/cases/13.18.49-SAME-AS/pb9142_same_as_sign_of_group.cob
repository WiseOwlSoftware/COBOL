*>--- conformance-case
*> id: pb9142_same_as_sign_of_group
*> rules: [GR-13.18.49.4-5, 2014-GR-13.18.49.3-5, GR-13.18.52.4-1, 2014-GR-13.18.52.3-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> ISO 13.18.49.4 GR5 (2002: 13.16.47.3, 2014: 13.18.49.3) gives the
      *> subject of the entry the SIGN clause of a group above data-name-1,
      *> "as though that SIGN clause had been specified for the subject".
      *> ISO 13.18.52.4 GR1 (2002: 13.16.50.3, 2014: 13.18.52.3): "The SIGN
      *> clause applies only to numeric items whose picture
      *> character-string contains the symbol 'S'."
      *> WiseOwl COBOL's reading (docs/conformance, D-SAME-AS-GROUP-SIGN):
      *> the copy of an item that conforms conforms. The clause has no effect
      *> on Z (alphanumeric), S (binary) and U (no S), and N has a separate
      *> sign.
      *> DERIVATION: N is PIC S9(3) SIGN LEADING SEPARATE -> 4 characters,
      *> -005. U is PIC 9(3) -> 007. S is a binary item that holds -6, shown
      *> through an edited item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9142G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G SIGN IS LEADING SEPARATE CHARACTER.
          05 A PIC X(3).
          05 E PIC S9(3) USAGE COMP.
          05 F PIC 9(3).
          05 D PIC S9(3).
       01 Z SAME AS A.
       01 S SAME AS E.
       01 U SAME AS F.
       01 N SAME AS D.
       01 X PIC ---9.
       01 L PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO Z
           MOVE -6 TO S
           MOVE S TO X
           MOVE 7 TO U
           MOVE -5 TO N
           MOVE FUNCTION LENGTH(N) TO L
           DISPLAY "Z=[" Z "] S=[" X "]"
           DISPLAY "U=[" U "] N=[" N "] LEN " L
           STOP RUN.
