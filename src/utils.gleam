import file_streams/file_stream
import gleam/bit_array
import gleam/io

pub fn load_input(f: String) -> String {
  file_stream.open_read(f)
  |> expect("failed to open file")
  |> file_stream.read_remaining_bytes()
  |> expect("failed to read bytes")
  |> bit_array.to_string()
  |> expect("failed to convert to string")
}

pub fn expect(res: Result(a, e), msg: String) -> a {
  case res {
    Ok(v) -> v
    Error(e) -> {
      echo e
      io.println_error(msg)
      panic
    }
  }
}

pub fn unwrap(res: Result(a, e)) -> a {
  let assert Ok(v) = res
  v
}
