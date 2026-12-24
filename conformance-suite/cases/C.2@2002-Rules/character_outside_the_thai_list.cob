      *>--- conformance-case
      *> id: character_outside_the_thai_list
      *> rules: [2002-GR-C.2.1-T1.16]
      *> source-format: fixed
      *>---
      *> §2002:8.1.2.1 GR4: the extended letters are "characters
      *> from the repertoire specified in Annex C", and the row
      *> Thai of §2002:C.2.1 lists those of its script by ranges.
      *> U+0E4F (thai character fongman), assigned in Unicode 3.2
      *> already, is of that script and in no range of the annex.
      *> The text makes it an extended letter in no implementation,
      *> so the word that holds it is illegal whatever the compile-
      *> time character set is (§2002:8.3.1.1). No letter of the
      *> script that Unicode 3.2 has is outside its ranges, so the
      *> test has a punctuation sign. A compiler that takes every
      *> character of the script accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTANNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X๏Y PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
