- **D-FORMATTED-SECONDS — the fraction of a seconds argument that a time format cannot hold** (ISO §2023:15.3.3.3, §2023:15.5.5; the FORMATTED-DATETIME and
  FORMATTED-TIME functions, editions 2014 and 2023). A standard numeric time form value is "a numeric value" of the number of seconds past midnight
  (§2023:15.5.5), so it can carry more fraction digits than the seconds subfield of the format has positions for. The standard says nothing about the digits
  that do not fit. **Wise Owl COBOL drops them: the value is truncated, never rounded**, so `18867.812479168304` shows as `27` with the format `hhmmss` and as
  `27.8124` with `hhmmss.ssss`. Truncating keeps the text no later than the instant it names, and never carries into the seconds, minutes, hours or date.
  <!-- maintainers: Witness: `conformance:wiseowl/cases/15.3.3-Common-time-formats/formatted_seconds_excess_precision`. -->
