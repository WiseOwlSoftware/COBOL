      *>--- conformance-case
      *> id: r85-perform-after-with-index-names
      *> rules: [1985-FMT-VI.6.21.2, 1985-GR-IV.4.4.1-p1,
      *>    1985-GR-VI.6.21.4-2, 1985-GR-VI.6.21.4-10,
      *>    1985-SR-VI.6.21.3-8]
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
      *> §1985:VI.6.21.4 GR10: "any change to the VARYING variable (the
      *> data item referenced by identifier-2 and index-name-1)" by the
      *> range "will be taken into consideration". S3 shows A and sets
      *> IX from 1 to 2, so the PERFORM goes on with 3, C. Fails if a
      *> counter of its own drives the loop: A, B, C.
      *> And "the AFTER variable (the data item referenced by
      *> identifier-5 and index-name-3)": the last PERFORM varies IX by
      *> AFTER, and S3 sets it from 1 to 2 again: A, C.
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
           PERFORM S3 VARYING IX FROM 1 BY 1 UNTIL IX > 3.
           PERFORM S3 VARYING I FROM 1 BY 1 UNTIL I > 1
               AFTER IX FROM 1 BY 1 UNTIL IX > 3.
           STOP RUN.
       S1.
           SET J TO IX.
           DISPLAY G E (IX).
       S2.
           SET I TO IX.
           DISPLAY G E (IX).
       S3.
           DISPLAY E (IX).
           IF IX = 1 SET IX UP BY 1.
