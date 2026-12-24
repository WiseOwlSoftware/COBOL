      *>--- conformance-case
      *> id: user_words_of_the_gujarati_row
      *> rules: [2014-GR-B.3.1-T1.19]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Gujarati:": 0A85-0A8B, 0A8D,
      *> 0A8F-0A91, 0A93-0AA8, 0AAA-0AB0, 0AB2-0AB3, 0AB5-0AB9,
      *> 0ABD, 0AD0, 0AE0.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 50 characters of the row,
      *> in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31GUJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 અઆઇઈઉઊઋઍએઐઑઓઔકખગઘઙચછજઝઞટઠડ-01 PIC X(4) VALUE "G-01".
       01 ઢણતથદધનપફબભમયરલળવશષસહઽૐૠ-02 PIC X(4) VALUE "G-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY અઆઇઈઉઊઋઍએઐઑઓઔકખગઘઙચછજઝઞટઠડ-01
           DISPLAY ઢણતથદધનપફબભમયરલળવશષસહઽૐૠ-02
           STOP RUN.
