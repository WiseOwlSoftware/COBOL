      *>--- conformance-case
      *> id: pb6963-partial-word-2-spaced
      *> rules: [GR-7.2.3.4-9, GR-7.2.4.4-8]
      *> accept: [2002, 2014, 2023]
      *> files: [PB6963L3.cpy]
      *> source-format: fixed
      *>---
      *> kb/Work PB6963 - partial-word-2 written with a separator space
      *> beside each delimiter places no space: it replaces characters
      *> inside the matched text-word. §2023:7.2.3.4 GR9f (cite.py
      *> --check: OK) "the library text-word is placed into the
      *> resultant text with the matched characters either replaced by
      *> partial-word-2 or deleted when partial-word-2 consists of zero
      *> text-words"; §2023:7.2.4.4 GR8f (cite.py --check: OK) "the
      *> matched characters of that source text-word are either
      *> replaced by partial-word-2". Only pseudo-text-2 places its
      *> separator space (the companion case
      *> pb6963-pseudo-text-2-separator-space-2002).
      *> EXPECTED OUTPUT, DERIVED. The library moves into AA-NAME,
      *> BB-CODE and DD-ZAP, the program into EE-TWO and CC-QQ; each
      *> name exists only as replaced, so a split word fails the
      *> compile and an unreplaced one names no data item:
      *>   COPY LEADING == AA- == BY == XX- ==    AA-NAME -> XX-NAME
      *>   COPY TRAILING == -CODE == BY == -ID == BB-CODE -> BB-ID
      *>   COPY TRAILING == -ZAP == BY == ==      DD-ZAP  -> DD
      *>   REPLACE LEADING == EE- == BY == XX- == EE-TWO  -> XX-TWO
      *>   REPLACE TRAILING == -QQ == BY == -ID == CC-QQ  -> CC-ID
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6963S3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XX-NAME  PIC X(5) VALUE SPACES.
       01  BB-ID    PIC X(3) VALUE SPACES.
       01  DD       PIC XX   VALUE SPACES.
       01  XX-TWO   PIC X(5) VALUE SPACES.
       01  CC-ID    PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB6963L3 REPLACING LEADING == AA- == BY == XX- ==
                                   TRAILING == -CODE == BY == -ID ==
                                   TRAILING == -ZAP == BY == ==.
           REPLACE LEADING == EE- == BY == XX- ==
                   TRAILING == -QQ == BY == -ID ==.
           MOVE "WORLD" TO EE-TWO.
           MOVE "CID" TO CC-QQ.
           DISPLAY "[" XX-NAME "]".
           DISPLAY "[" BB-ID "]".
           DISPLAY "[" DD "]".
           DISPLAY "<" XX-TWO ">".
           DISPLAY "<" CC-ID ">".
           STOP RUN.
