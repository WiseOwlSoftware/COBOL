      *>--- conformance-case
      *> id: pb6498-goto-alter-paragraph-of-duplicated-section-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-L2.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.1 SRL2.1: "uniqueness must be established through a sequence of qualifiers which
      *> precludes any ambiguity of reference"; SRL2.2: "A name can be qualified even though it does not
      *> need qualification". S1 is declared twice and P2 lies in only one of them, so the reference 
      *> P2 OF S1 identifies one paragraph in GO TO, GO TO DEPENDING and ALTER (both operands).
      *>  Expected output: S1 P2, S1 P4 (DEPENDING ON 2), then the altered P5 reaches S1B P3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6498G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           GO TO P2 OF S1.
       P0B.
           GO TO P3 OF S1 P4 OF S1 DEPENDING ON N.
           STOP RUN.
       P0C.
           ALTER P5 OF S1 TO PROCEED TO P3 OF S1.
           GO TO P5 OF S1.
       S1 SECTION.
       P2.
           DISPLAY "S1 P2".
           GO TO P0B.
       P4.
           DISPLAY "S1 P4".
           GO TO P0C.
       P5.
           GO TO P2.
       S1 SECTION.
       P3.
           DISPLAY "S1B P3".
           STOP RUN.
