      *>--- conformance-case
      *> id: pb8026-pop-in-library-text-exhausts-the-stack
      *> rules: [GR-7.3.20.4-2]
      *> accept: {from: 2023}
      *> files: [PB8026O.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.20.4 GR2: "the state was restored by a successful POP
      *> directive" - the POP in library text restores the one state saved,
      *> so the POP after the COPY statement is unsuccessful: it restores
      *> nothing, the text goes on in free form, and the compiler warns,
      *> COBOL2297.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8026D.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>PUSH SOURCE
       >>SOURCE FORMAT IS FREE
COPY PB8026O.
>>SOURCE FORMAT IS FREE
>>POP SOURCE
DISPLAY "STILL FREE"
STOP RUN.
