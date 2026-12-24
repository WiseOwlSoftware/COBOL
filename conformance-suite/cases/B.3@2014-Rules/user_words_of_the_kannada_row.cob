      *>--- conformance-case
      *> id: user_words_of_the_kannada_row
      *> rules: [2014-GR-B.3.1-T1.27]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Kannada:": 0C85-0C8C, 0C8E-0C90,
      *> 0C92-0CA8, 0CAA-0CB3, 0CB5-0CB9, 0CDE, 0CE0-0CE1.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 52 characters of the row,
      *> in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31KAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ಅಆಇಈಉಊಋಌಎಏಐಒಓಔಕಖಗಘಙಚಛಜಝಞಟಠ-01 PIC X(4) VALUE "K-01".
       01 ಡಢಣತಥದಧನಪಫಬಭಮಯರಱಲಳವಶಷಸಹೞೠೡ-02 PIC X(4) VALUE "K-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ಅಆಇಈಉಊಋಌಎಏಐಒಓಔಕಖಗಘಙಚಛಜಝಞಟಠ-01
           DISPLAY ಡಢಣತಥದಧನಪಫಬಭಮಯರಱಲಳವಶಷಸಹೞೠೡ-02
           STOP RUN.
