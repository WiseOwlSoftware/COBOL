      *>--- conformance-case
      *> id: g2mid06-interface-prototype-same-name
      *> rules: [2002-SR-11.6.2-4]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2mid06-interface-prototype-same-name-control
      *> source-format: fixed
      *>---
      *> §2002:11.6.2 SR4 - "no inherited method prototype shall have
      *> the same name as the method prototype declared by this method
      *> definition": G2MIDJ inherits the prototype M of G2MIDI and
      *> declares a prototype M of the same signature.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2MIDI.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
       END METHOD M.
       END INTERFACE G2MIDI.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2MIDJ INHERITS FROM G2MIDI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE G2MIDI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M.
       PROCEDURE DIVISION.
       END METHOD M.
       END INTERFACE G2MIDJ.
