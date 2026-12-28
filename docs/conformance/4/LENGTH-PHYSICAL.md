---
order: 7
---
> ⚖ **DETERMINATION — `FUNCTION LENGTH`'s `PHYSICAL` argument (§2023:15.50.4 RV8, §2014:15.46.3 RV8)**.
> Rule 8 splits on whether argument-1 "is physically located where it is defined": if it is not, the returned
> value "includes only the length of the implementor-defined pointer"; if it is, "LENGTH returns the same value
> that would be returned had the PHYSICAL argument not been specified".
> **Wise Owl COBOL determines that a variable-length group IS physically located where it is defined**, so `PHYSICAL`
> is accepted and semantically transparent — it returns the rule-7 value. Grounds: the rule asks about argument-1, the
> group itself, and the group's storage is the record (or the part of a record) its description entry defines; nothing
> stands in its place that leads to it from elsewhere. Some of its SUBORDINATE items do live elsewhere: each
> dynamic-capacity table is an array of its own outside the record (A.1 item 61), and a dynamic-length item holds its
> content outside it too (§2023:8.5.1.10.3 leaves the place to the implementor). That does not move the group, and rule 7,
> whose value the rule prescribes for a group located where it is defined, counts those items by their current length and
> capacity. <!-- maintainers: Pinned by `conformance:cases/15.50.4-Returned-value-rules/pb24_length_physical_keyword`, which asserts each PHYSICAL form equals
> its plain form. --> **The same determination governs `FUNCTION BYTE-LENGTH`'s `PHYSICAL` argument (§2023:15.14.4 RV7,
> "the length of argument-1 in number of bytes")** — accepted (§2023:15.14.2) and equal
> to the rule-6 sum. <!-- maintainers: pinned by `conformance:cases/13.18.29-GROUP-USAGE/pb61_length_byte_length_rule_branches` -->
