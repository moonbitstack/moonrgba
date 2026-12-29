// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// CSS colour parse error type.

///|
/// Why a string is not a CSS colour.
#derive(Eq, Debug)
pub(all) suberror Refused {
  /// The text did not continue the way the syntax required, at this offset.
  Unexpected(at~ : Int32, got~ : String, want~ : String)
  /// A function or keyword that is valid CSS but not a colour this library
  /// knows, at this offset.
  Unknown(at~ : Int32, got~ : String)
}

///|
pub impl Show for Refused with fn output(self, logger) {
  match self {
    Unexpected(at~, got~, want~) =>
      logger.write_string("at \{at}: got \{got}, want \{want}")
    Unknown(at~, got~) => logger.write_string("at \{at}: unknown \{got}")
  }
}

///|
pub extend Refused with Debug::{to_repr}

///|
pub extend Refused with Show::{to_string, output}

///|
pub extend Refused with Eq::{equal, not_equal}
