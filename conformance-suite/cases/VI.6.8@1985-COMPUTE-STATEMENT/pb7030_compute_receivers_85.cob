      *>--- conformance-case
      *> id: pb7030_compute_receivers_85
      *> rules: [1985-SR-VI.6.8.3-1, 1985-FMT-VI.6.8.2,
      *>    2014-FMT-14.9.7.1, FMT-14.9.8.2]
      *> accept: [85, 2014, 2023]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.8.3 SR1 - identifier-1 is an elementary numeric
      *> item or an elementary numeric edited item. §1985:VI.6.8.4 GR2
      *> - the expression is developed once and stored in each
      *> receiver. L1: COMPUTE N ED = 6 * 7 stores 42 in the numeric
      *> N (42) and the edited ED (" 42"). L2: ROUNDED, COMPUTE R
      *> ROUNDED = 10 / 3 stores 3.3 in a PIC 9V9 receiver. L3: ON SIZE
      *> ERROR, COMPUTE S = 99 + 1 into PIC 99 takes the size error and
      *> leaves S at 7; L4: NOT ON SIZE ERROR is taken for COMPUTE S =
      *> 8 + 1 (S 9). §1985:VI.6.8.4 GR1 - an expression of a single
      *> literal sets the item: L5 COMPUTE S = 5.
      *> §1985:VI.6.8.2 - the word ON of ON SIZE ERROR and NOT ON SIZE
      *> ERROR is optional: L6 and L7 repeat L3 and L4 without ON, with
      *> the same results (S stays 5, then 9).
      *> §1985:VI.6.8.2 - each identifier-1 has a ROUNDED of its own. L8:
      *> the result 3.5 is rounded for N, 4, and truncated for S, 3. L9:
      *> the phrase stands with the second receiver alone: N is 3, S is
      *> 4. Fails if the ROUNDED of one receiver holds for all, or if one
      *> of a later receiver is dropped.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030J1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       01  ED PIC ZZ9.
       01  R PIC 9V9.
       01  S PIC 99 VALUE 7.
       01  S-E PIC Z9.
       01  N-E PIC Z9.
       01  R-E PIC 9.9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE N ED = 6 * 7.
           MOVE N TO N-E
           DISPLAY "L1 " N-E " " ED.
           COMPUTE R ROUNDED = 10 / 3.
           MOVE R TO R-E
           DISPLAY "L2 " R-E.
           COMPUTE S = 99 + 1
               ON SIZE ERROR DISPLAY "L3 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L3 NO SIZE ERROR"
           END-COMPUTE.
           MOVE S TO S-E
           DISPLAY "L3 " S-E.
           COMPUTE S = 8 + 1
               ON SIZE ERROR DISPLAY "L4 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L4 NO SIZE ERROR"
           END-COMPUTE.
           MOVE S TO S-E
           DISPLAY "L4 " S-E.
           COMPUTE S = 5.
           MOVE S TO S-E
           DISPLAY "L5 " S-E.
           COMPUTE S = 99 + 1
               SIZE ERROR DISPLAY "L6 SIZE ERROR"
               NOT SIZE ERROR DISPLAY "L6 NO SIZE ERROR"
           END-COMPUTE.
           MOVE S TO S-E
           DISPLAY "L6 " S-E.
           COMPUTE S = 8 + 1
               SIZE ERROR DISPLAY "L7 SIZE ERROR"
               NOT SIZE ERROR DISPLAY "L7 NO SIZE ERROR"
           END-COMPUTE.
           MOVE S TO S-E
           DISPLAY "L7 " S-E.
           COMPUTE N ROUNDED S = 7 / 2.
           MOVE N TO N-E.
           MOVE S TO S-E.
           DISPLAY "L8 " N-E " " S-E.
           COMPUTE N S ROUNDED = 7 / 2.
           MOVE N TO N-E.
           MOVE S TO S-E.
           DISPLAY "L9 " N-E " " S-E.
           STOP RUN.
