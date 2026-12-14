      *>--- conformance-case
      *> id: w85_pb7024_text_name_one_library
      *> rules: [1985-SR-IV.4.3.8.1-L2.7]
      *> accept: [85]
      *> files: [W85QTX.cpy]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.1 SRL2.7 - "If more than one COBOL library is
      *> available to the compiler during compilation, text-name must be
      *> qualified each time it is referenced." The legal form when one
      *> library is available: the text-name W85QTX is referenced
      *> unqualified, and its text is copied (§1985:XII.2.4 GR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85TXONE.
       PROCEDURE DIVISION.
       P1.
           COPY W85QTX.
           STOP RUN.
