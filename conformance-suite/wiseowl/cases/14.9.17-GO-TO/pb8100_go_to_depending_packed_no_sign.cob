      *>--- conformance-case
      *> id: pb8100_go_to_depending_packed_no_sign
      *> rules: [GR-14.9.17.4-2, 2002-GR-14.8.16.3-2,
      *>     2014-GR-14.9.16.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8100. §2023:14.9.17.4 GR2 (§2002:14.8.16.3 GR2 and
      *> §2014:14.9.16.3 GR2 the same): where the content of
      *> identifier-1 is not numeric and checking for
      *> EC-DATA-INCOMPATIBLE is not enabled, "no transfer occurs and
      *> control passes to the next statement in the normal sequence
      *> for execution."
      *> In WiseOwl's packed-decimal representation the bytes 00 10
      *> hold digits 0, 0, 1 and a sign position of zero, which is no
      *> sign, so the content is not numeric; the bytes 00 2C hold
      *> +2, and the statement transfers to P2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8100P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GD PIC X(2) VALUE X"0010".
       01 ND REDEFINES GD PIC S9(3) USAGE PACKED-DECIMAL.
       PROCEDURE DIVISION.
       T1.
           GO TO P1 P2 DEPENDING ON ND.
           DISPLAY "NO SIGN".
           MOVE X"002C" TO GD.
           GO TO P1 P2 DEPENDING ON ND.
           DISPLAY "NO TRANSFER".
           STOP RUN.
       P1.
           DISPLAY "P1".
           STOP RUN.
       P2.
           DISPLAY "P2".
           STOP RUN.
