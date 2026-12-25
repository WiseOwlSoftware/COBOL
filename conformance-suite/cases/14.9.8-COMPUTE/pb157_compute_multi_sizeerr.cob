      *>--- conformance-case
      *> id: pb157_compute_multi_sizeerr
      *> rules: [GR-14.9.8.4-2, 2014-FMT-14.9.7.1, 2014-GR-14.9.7.3-2,
      *>    GR-14.7.5-L2.2, 2002-GR-14.6.4-L2.2, 2014-GR-14.7.4-L2.2,
      *>    1985-GR-VI.6.4.2-p2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB157MS.
      *> kb/Work PB157 - 14.9.8.4 GR2 via 14.7.5's storing rule: ONE
      *> value stored into EACH receiver left-to-right; a receiver whose
      *> store overflows is left UNCHANGED while the others take the
      *> value, and the ON SIZE ERROR imperative runs ONCE after the
      *> stores. The only prior multi-receiver size-error golden (ca5b)
      *> failed BOTH receivers, so the MIXED direction - the partial
      *> commit - had never been observed.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(6) VALUE 0.
       01 SML PIC 9(2) VALUE 99.
       01  BIG-E PIC ZZZZZ9.
       01  SML-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE BIG SML = 123456
               ON SIZE ERROR DISPLAY "SE"
               NOT ON SIZE ERROR DISPLAY "OK"
           END-COMPUTE
           MOVE BIG TO BIG-E
           MOVE SML TO SML-E
           DISPLAY "BIG=" BIG-E " SML=" SML-E
           STOP RUN.
