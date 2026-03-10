import gleam/int
import gleam/io
import gleam/list
import gleam/string
import gleam/uri

// demo showing behaviour of old vs fixed char predicate and parsing
fn old_char_ok(char: Int) -> Bool {
  { 48 >= char && char <= 57 }
  || { 65 >= char && char <= 90 }
  || { 97 >= char && char <= 122 }
  || char == 58
  || char == 46
}

fn new_char_ok(char: Int) -> Bool {
  { char >= 48 && char <= 57 }
  || { char >= 65 && char <= 90 }
  || { char >= 97 && char <= 122 }
  || char == 58
  || char == 46
}

fn bool_to_str(b: Bool) -> String {
  case b {
    True -> "true"
    False -> "false"
  }
}

fn char_codeunit(ch: String) -> Int {
  // get the integer value of the first utf codepoint in the string
  case string.to_utf_codepoints(ch) {
    [cp, ..] -> string.utf_codepoint_to_int(cp)
    [] -> 0
  }
}

pub fn main() {
  let codes = [50, 97, 46, 91, 58]
  // print compare for some selected code points
  list.each(codes, fn(c) {
    io.println(
      string.concat([
        "code ",
        int.to_string(c),
        ": old=",
        bool_to_str(old_char_ok(c)),
        ", new=",
        bool_to_str(new_char_ok(c)),
      ]),
    )
  })

  // also check all lowercase ASCII letters to see what the old predicate does
  let letters = string.split("abcdefghijklmnopqrstuvwxyz", "")
  io.println("letter checks:")
  list.each(letters, fn(ch) {
    let code = char_codeunit(ch)
    io.println(
      string.concat([
        "code ",
        int.to_string(code),
        " (",
        ch,
        "):",
        " old=",
        bool_to_str(old_char_ok(code)),
        ", new=",
        bool_to_str(new_char_ok(code)),
      ]),
    )
  })

  // now try a collection of real IPv6 literals
  let ipv6s = [
    "[::1]",
    "[2600:1406:bc00:53::b81e:94c8]",
    "[2001:db8::ff00:42:8329]",
    "[fe80::1]",
    // link-local
    "[::ffff:192.0.2.128]",
    // IPv4-mapped
  ]

  list.each(ipv6s, fn(lit) {
    let uri_str = string.concat(["http://", lit])
    let res = uri.parse(uri_str)
    io.println(string.concat(["input=", uri_str]))
    io.println(
      string.concat([
        "  result=",
        case res {
          Ok(u) -> uri.to_string(u)
          Error(_) -> "<error>"
        },
      ]),
    )
    // show how old predicate would classify each character
    io.println("  validated chars:")
    list.each(string.split(lit, ""), fn(ch) {
      let code = char_codeunit(ch)
      io.println(
        string.concat([
          "    ",
          ch,
          ": old=",
          bool_to_str(old_char_ok(code)),
          ", new=",
          bool_to_str(new_char_ok(code)),
        ]),
      )
    })
  })
}
