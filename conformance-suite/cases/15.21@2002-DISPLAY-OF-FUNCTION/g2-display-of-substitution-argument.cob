      *>--- conformance-case
      *> id: g2-display-of-substitution-argument
      *> rules: [2002-AR-15.21.2-2, 2014-RV-15.6-T22.17,
      *>    2014-RV-15.23.3-1, 2014-RV-15.23.3-4, 2014-FMT-15.23.1,
      *>    RV-15.26.4-1, 2002-RV-15.21.3-1, AR-15.26.3-2,
      *>    2002-FMT-15.21.1, RV-15.6-T21.20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.21.2 AR2 - "Argument-2 shall be of class alphabetic or
      *> alphanumeric and shall be one character position in length.
      *> Argument-2 specifies an alphanumeric substitution character"
      *> for national characters with no alphanumeric correspondent.
      *> Each permitted form is written: a PIC X item (class
      *> alphanumeric), a PIC A item (class alphabetic) and a
      *> one-character alphanumeric literal.
      *> §2002:15.21.3 RV1 leaves the correspondence to the implementor;
      *> WiseOwl documents it as the total identity, every national
      *> character having its alphanumeric correspondent
      *> (docs/conformance/7/DOC-A.1-33.md), so §2002:15.21.3 RV2's
      *> substitution never fires and each result is argument-1's
      *> characters, of length 3 (§2002:15.21.3 RV4):
      *>   SX  DISPLAY-OF(NN, SUBX)  -> [ABC]
      *>   SA  DISPLAY-OF(NN, SUBA)  -> [ABC]
      *>   SL  DISPLAY-OF(NN, "#")   -> [ABC]
      *>   LEN LENGTH(DISPLAY-OF(NN, "#")) -> 003
      *> (Basic letters correspond on every implementation; whether any
      *> other national character has a correspondent is the
      *> implementor's, so no leg uses one.)
      *> A leg fails if a permitted argument-2 form is refused, if the
      *> substitute replaces a basic letter, or if argument-2 alters the
      *> length.
      *> The over-long argument-2 is refused by
      *> g2-display-of-arg2-length-refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DSO01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN      PIC N(3) VALUE N"ABC".
       01  SUBA    PIC A VALUE "Q".
       01  SUBX    PIC X VALUE "?".
       01  R       PIC X(3).
       01  L       PIC 9(3).
       01  LX REDEFINES L PIC X(3).
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE FUNCTION DISPLAY-OF(NN, SUBX) TO R
           DISPLAY "SX=[" R "]"
           MOVE FUNCTION DISPLAY-OF(NN, SUBA) TO R
           DISPLAY "SA=[" R "]"
           MOVE FUNCTION DISPLAY-OF(NN, "#") TO R
           DISPLAY "SL=[" R "]"
           MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(NN, "#")) TO L
           DISPLAY "LEN=" LX
           STOP RUN.
