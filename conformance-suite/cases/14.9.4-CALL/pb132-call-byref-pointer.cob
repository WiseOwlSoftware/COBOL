      *>--- conformance-case
      *> id: pb132-call-byref-pointer
      *> rules: [2002-SR-14.8.4.2-11, 2014-SR-14.9.4.2-10,
      *>    SR-14.9.4.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb132-call-byref-pointer-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR10 (§2014:14.9.4.2 SR10, §2002:14.8.4.2
      *> SR11): "If the BY REFERENCE phrase is specified or implied for
      *> an identifier-2, that identifier shall be neither a
      *> strongly-typed group item nor a data item of class object or
      *> pointer." PT is of class pointer, and the marked CALL writes
      *> no phrase before it, so BY REFERENCE is assumed
      *> (§2023:14.9.4.4 GR5). The control writes BY CONTENT. Fails if
      *> a compiler applies the rule only where the words BY REFERENCE
      *> are written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PT TO NULL
<<         CALL "PB132N3S" USING PT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N3S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE POINTER.
       PROCEDURE DIVISION USING L.
       P1.
           IF L = NULL DISPLAY "NULL" ELSE DISPLAY "NOT NULL" END-IF
           GOBACK.
       END PROGRAM PB132N3S.
       END PROGRAM PB132N3.
