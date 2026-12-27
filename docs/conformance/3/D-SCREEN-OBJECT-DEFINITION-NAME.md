- **D-SCREEN-OBJECT-DEFINITION-NAME — a screen-name declared in a factory definition or an instance definition, named in a
  method (§2023:13.9.3 SR1, §2023:8.4.6.2.2; §2014:13.9.2 SR1, §2014:8.4.5.1.1; §2002:13.8.2 SR1, §2002:8.4.5.1.1)**: The
  screen section
  "may be specified only in a factory definition or an instance definition, but not in a method definition" (§2023:13.9.3 SR1),
  and the statements of a class are in its methods, each of them
  "directly contained within that factory definition or instance definition" (§2023:10.4). A method names a name of the
  definition around it only when that name is global
  ("A local name may be referenced only in the source element in which it is declared", §2023:8.4.6.2.1), and the text lists the
  names that are global by their place:
  "A constant-name, data-name, record-name, file-name, or type-name declared in a source element for an object definition, whether factory or instance, is a global name"
  (§2023:8.4.6.2.2). The list has no screen-name, and
  "The GLOBAL clause shall not be specified in a factory definition, an instance definition, or a method definition"
  (§2023:13.18.27.3 SR4). Read by the list alone, no statement could name a screen record that SR1 allows. **A screen-name
  declared in the screen section of a factory definition or an instance definition is a global name, as a data-name declared
  there is**, at every edition, so the methods of that definition name it. The 2023 text supports it: a data-name identifies
  also
  "a screen item described in a screen description entry" (§2023:8.3.2.2.6). The 2002 and 2014 texts have the shorter lists
  (§2002:8.4.5.1.1: constant-name, data-name, file-name; §2014:8.4.5.1.1 adds type-name), no such definition of a data-name,
  and the same two syntax rules (§2002:13.8.2 SR1 with §2002:13.16.25.2 SR4, §2014:13.9.2 SR1 with §2014:13.18.27.2 SR4); the
  determination is the same there. <!-- maintainers: Test:
  `conformance-suite/cases/13.8@2002-Screen-section/scr-show-screen-section-in-a-class`. -->
