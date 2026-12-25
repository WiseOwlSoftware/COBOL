      *>--- conformance-case
      *> id: w85_pb7035_alter_within_independent_segment
      *> rules: [1985-SR-XVI.3.3.1-p1, 1985-GR-VI.6.7.4-2]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB7035): the legal use of ALTER on
      *> a GO TO of an independent segment. §1985:XVI.3.3.1 "A GO TO
      *> statement in a section whose segment-number is greater than
      *> or equal to 50 must not be referred to by an ALTER statement
      *> in a section with a different segment-number." Here the GO
      *> TO of IA-JUMP (section IA, segment 60) is altered from IA
      *> itself and the GO TO of IB-JUMP (section IB, segment 60) is
      *> altered from IA, a different section of the same segment 60,
      *> so each ALTER is in a section with the same segment-number.
      *> §1985:VI.6.7.4 GR1 makes control go to the new
      *> procedure-name-2: IA-JUMP goes to IA-3, IB-JUMP to IB-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035A.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO IA-1.
       IA-SEC SECTION 60.
       IA-1.
           ALTER IA-JUMP TO PROCEED TO IA-3.
           ALTER IB-JUMP TO PROCEED TO IB-2.
           GO TO IA-JUMP.
       IA-JUMP.
           GO TO IA-2.
       IA-2.
           DISPLAY "IA-2 NOT TAKEN".
       IA-3.
           DISPLAY "IA-3".
           GO TO IB-1.
       IB-SEC SECTION 60.
       IB-1.
           GO TO IB-JUMP.
       IB-JUMP.
           GO TO IB-3.
       IB-2.
           DISPLAY "IB-2".
           STOP RUN.
       IB-3.
           DISPLAY "IB-3 NOT TAKEN".
           STOP RUN.
