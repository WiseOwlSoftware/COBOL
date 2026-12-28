- **D-OMITTED-INTRINSIC — an omitted parameter given to an intrinsic function raises the omitted-argument condition of its
  element (§2023:8.4.3.2.4 GR8; §2023:14.9.4.4 GR12; §2023:14.9.23.4 GR10)**: a reference to a parameter whose omitted-argument
  condition is true sets EC-FUNCTION-ARG-OMITTED, EC-PROGRAM-ARG-OMITTED or EC-OO-ARG-OMITTED "except as an argument or in the
  omitted-argument condition". As the argument of a program, a user-defined function or a method the exemption has a meaning: the
  corresponding formal parameter is omitted in its turn (§2023:8.8.4.8.4 GR1c; §2014:8.8.4.1.7.3 GR1c), and Wise Owl COBOL forwards it without a raise. As the
  argument of an INTRINSIC function it has none: the function has no formal parameter that could be omitted, the word OMITTED may not
  be written for it (§2023:8.4.3.2.3 SR7; §2014:8.4.2.2.2 SR7), and no rule says which value the function takes, so the standard leaves the result
  undefined (§2023:4.4 GR2; §2014:3.4). **Wise Owl COBOL raises the element's own condition there when its checking is enabled**, so
  `FUNCTION UPPER-CASE (X)` on an omitted X is reported, not computed from a value nobody supplied; with checking off the function reads
  the empty value every other reference reads. The texts of COBOL-2002 (§2002:8.4.2.2.3 GR7, §2002:14.8.4.3 GR12, §2002:14.8.22.3
  GR10, all three with EC-PROGRAM-ARG-OMITTED) and COBOL-2014 (§2014:8.4.2.2.3 GR8) have the same words, and the determination is the same.
  Rejected: to pass the empty value without a raise, which gives a defined-looking result to a program error.
  <!-- maintainers: Code site: `OmittedFormal.Raise`; pinned by
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb7802_omitted_formal_to_intrinsic`, beside
  `conformance:cases/8.4.3.2-Function-identifier/pb7802_omitted_formal_forwarded_to_function` for the forwarded parameter. -->
