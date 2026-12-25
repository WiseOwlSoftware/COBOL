      *>--- conformance-case
      *> id: r85-picture-counts-and-places-control
      *> rules: [1985-GR-VI.5.9.4-3, 1985-GR-VI.5.9.4-8,
      *>    1985-GR-VI.5.9.5-6, 1985-GR-VI.5.9.5-8, 1985-GR-VI.5.9.5-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The nearest legal strings of the PICTURE rules whose violations
      *> are r85-picture-without-a-digit-position,
      *> r85-picture-19-positions-with-p,
      *> r85-picture-edited-19-positions-with-p,
      *> r85-picture-db-not-rightmost, r85-picture-minus-in-the-middle,
      *> r85-picture-suppression-on-both-sides and
      *> r85-picture-minus-and-currency-floating: each of those is this
      *> program with one string changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PCPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC S9V9.
       01  W-B PIC 9(16)PP.
       01  W-C PIC Z(16)PP.
       01  W-D PIC 999DB.
       01  W-E PIC 99-.
       01  W-F PIC ZZ.99.
       01  W-G PIC --999.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
