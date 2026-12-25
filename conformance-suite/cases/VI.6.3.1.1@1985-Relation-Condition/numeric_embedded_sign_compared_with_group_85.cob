      *>--- conformance-case
      *> id: numeric_embedded_sign_compared_with_group_85
      *> rules: [1985-GR-VI.6.3.1.1.2-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.2 GR2: "If the nonnumeric operand is a group
      *> item, the numeric operand is treated as though it were moved to
      *> a group item of the same size as the numeric data item", and in
      *> a move to a group "there is no conversion of data from one form
      *> of internal representation to another" (§1985:VI.6.19.4 GR5).
      *> So the group of the relation holds the characters of the item,
      *> its sign among them, whatever they are. MOVE SE TO GS stores
      *> the same characters in GS: E1 is true, and E2 with the sign in
      *> the first character and the group as the subject. The
      *> elementary move drops the sign: ES is "05", and the group GS is
      *> not equal to it (E3). Fails if the item is moved to an
      *> elementary item for a group operand too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NESGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SE  PIC S99 VALUE -5.
       01  SL  PIC S99 SIGN IS LEADING VALUE -5.
       01  ES  PIC XX.
       01  GS.
           05  GS1 PIC XX.
       01  GL.
           05  GL1 PIC XX.
       PROCEDURE DIVISION.
       P1.
           MOVE SE TO GS.
           MOVE SL TO GL.
           MOVE SE TO ES.
           IF SE = GS DISPLAY "E1 T" ELSE DISPLAY "E1 F".
           IF GL = SL DISPLAY "E2 T" ELSE DISPLAY "E2 F".
           IF GS = ES DISPLAY "E3 T" ELSE DISPLAY "E3 F".
           STOP RUN.
