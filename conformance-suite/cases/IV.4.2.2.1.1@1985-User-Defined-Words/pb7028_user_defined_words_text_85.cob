      *>--- conformance-case
      *> id: pb7028_user_defined_words_text_85
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.15]
      *> accept: [85]
      *> source-format: fixed
      *> files: [PB7028TX.cpy]
      *>---
      *> kb/Work PB7028: §1985:IV.4.2.2.1.1 (cite.py: OK) lists
      *> the text-names among the user-defined words, and (§1985:III.2
      *> p315, cite.py: OK) "Text-Name. A user-defined word which
      *> identifies library text."
      *> The COPY statement names the library text it copies by a
      *> text-name, here PB7028TX, formed of letters and digits, and
      *> the text is a file beside the program. The library text holds
      *> one data description entry, the copied text replaces the COPY
      *> statement and the compiler treats it as written in the source
      *> program (§1985:XII.2.4 GR2, cite.py: OK: "The effect of
      *> processing a COPY statement is that the library text
      *> associated with text-name-1 is copied into the source
      *> program").
      *> Derivation: the entry FROM-TXT of the library text has the
      *> value TXT, so the DISPLAY shows TXT. The data-name TXT-DATA
      *> declared after the COPY statement shows DAT.
      *> How it can fail: a compiler that does not find the library
      *> text by its text-name or does not resume the source after the
      *> copied text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028UDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PB7028TX.
       01  TXT-DATA PIC X(3) VALUE "DAT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FROM-TXT " " TXT-DATA.
           STOP RUN.
