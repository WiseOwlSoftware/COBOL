      *>--- conformance-case
      *> id: user_words_of_the_bengali_row
      *> rules: [2014-GR-B.3.1-T1.15]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Bengali:": 0985-098C, 098F-0990,
      *> 0993-09A8, 09AA-09B0, 09B2, 09B6-09B9, 09DC-09DD,
      *> 09DF-09E1, 09F0-09F1.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 51 characters of the row,
      *> in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31BEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 অআইঈউঊঋঌএঐওঔকখগঘঙচছজঝঞটঠডঢ-01 PIC X(4) VALUE "B-01".
       01 ণতথদধনপফবভমযরলশষসহড়ঢ়য়ৠৡৰৱ-02 PIC X(4) VALUE "B-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY অআইঈউঊঋঌএঐওঔকখগঘঙচছজঝঞটঠডঢ-01
           DISPLAY ণতথদধনপফবভমযরলশষসহড়ঢ়য়ৠৡৰৱ-02
           STOP RUN.
