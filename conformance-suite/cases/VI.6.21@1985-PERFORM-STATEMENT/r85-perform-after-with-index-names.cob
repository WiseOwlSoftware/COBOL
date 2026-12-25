      *>--- conformance-case
      *> id: r85-perform-after-with-index-names
      *> rules: [1985-FMT-VI.6.21.2, 1985-GR-IV.4.4.1-p1,
      *>    1985-GR-VI.6.21.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.2, format 4: the AFTER phrase takes an
      *> identifier or an index-name, FROM an identifier, an index-name
      *> or a literal, BY an identifier or a literal.
      *> First the index-name IX is varied by AFTER, FROM the
      *> identifier I: 1 1, 1 2, 1 3, then 2 2, 2 3. Then the
      *> identifier J is varied by AFTER, FROM the index-name IX BY the
      *> identifier K, which is 2: 1 1, 1 3, then 2 2, 2 4.
      *> §1985:VI.6.21.4 GR2: an index-name of the AFTER phrase with an
      *> identifier in "the associated FROM phrase", whose value is
      *> positive each time, 1 and then 2. Fails if the identifier is
      *> read once only or not at all: 2 1 would be shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PFAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC X(4) VALUE "ABCD".
       01  TT REDEFINES T.
           05  E PIC X OCCURS 4 TIMES INDEXED BY IX.
       01  G.
           05  I PIC 9.
           05  J PIC 9.
       01  K PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           PERFORM S1 VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER IX FROM I BY 1 UNTIL IX > 3.
           PERFORM S2 VARYING IX FROM 1 BY 1 UNTIL IX > 2
               AFTER J FROM IX BY K UNTIL J > 4.
           STOP RUN.
       S1.
           SET J TO IX.
           DISPLAY G E (IX).
       S2.
           SET I TO IX.
           DISPLAY G E (IX).
