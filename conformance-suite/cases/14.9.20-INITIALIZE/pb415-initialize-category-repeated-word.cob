      *>--- conformance-case
      *> id: pb415-initialize-category-repeated-word
      *> rules: [SR-14.9.20.3-6, FMT-14.9.20.2, 2014-FMT-14.9.19.1,
      *>    2014-SR-14.9.19.2-5, 2002-SR-14.8.19.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: initialize-category-list-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.3 SR6 (§2014:14.9.19.2 SR5, §2002:14.8.19.2
      *> SR5): "The same category shall not be repeated in a REPLACING
      *> phrase." NUMERIC is written twice in the list of category
      *> names before one BY. (The choice indicators of the general
      *> format say the same of one list, §2023:5.2.6.4.) Fails if the
      *> marked line is accepted in silence, as by a compiler that
      *> compares the lists with each other and not the names within a
      *> list. The 1985 format has one category name before BY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415NREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N1 PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN.
<<         INITIALIZE G REPLACING NUMERIC NUMERIC DATA BY 7.
           STOP RUN.
