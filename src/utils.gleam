import file_streams/file_stream
import file_streams/file_stream_error
import gleam/bit_array
import gleam/io
import gleam/result

pub fn load_input(f: String) -> String {
  file_stream.open_read(f)
  |> expect("failed to open file")
  |> file_stream.read_remaining_bytes()
  |> expect("failed to read bytes")
  |> bit_array.to_string()
  |> expect("failed to convert to string")
}

pub fn try_load_input(f: String) -> Result(String, String) {
  use fs <- result.try(
    file_stream.open_read(f) |> result.map_error(file_stream_error.describe),
  )

  use bytes <- result.try(
    file_stream.read_remaining_bytes(fs)
    |> result.map_error(file_stream_error.describe),
  )

  use data <- result.try(
    bit_array.to_string(bytes)
    |> result.replace_error("Failed to convert to string"),
  )

  Ok(data)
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
