      *>--- conformance-case
      *> id: SR-13_10_3-4
      *> rules: [SR-13.10.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR4: the length of data-name-1 shall not depend
      *> on constant-name-1. WS-ITEM is described without C-LEN, so
      *> C-LEN is 12, and WS-OTHER, described with C-LEN after it, has
      *> 12 characters. The refusal of a circular length has tests of
      *> its own, such as pb1231-constant-length-cycle.
      *> Fails if the use of a constant in a later description is taken
      *> for a dependence of the measured item, or if C-LEN is not 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC X(12).
       01 C-LEN CONSTANT AS LENGTH OF WS-ITEM.
       01 WS-OTHER PIC X(C-LEN).
       01 WS-N PIC Z9.
       PROCEDURE DIVISION.
           MOVE C-LEN TO WS-N
           DISPLAY WS-N
           MOVE FUNCTION LENGTH(WS-OTHER) TO WS-N
           DISPLAY WS-N
           STOP RUN.
