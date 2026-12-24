      *>--- conformance-case
      *> id: user_words_of_the_hebrew_row
      *> rules: [2014-GR-B.3.1-T1.5]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Hebrew:": 05D0-05EA, 05F0-05F2.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 30 characters of the row,
      *> in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31HEB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 אבגדהוזחטיךכלםמןנסעףפץצקרש-01 PIC X(4) VALUE "H-01".
       01 תװױײ-02 PIC X(4) VALUE "H-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY אבגדהוזחטיךכלםמןנסעףפץצקרש-01
           DISPLAY תװױײ-02
           STOP RUN.
