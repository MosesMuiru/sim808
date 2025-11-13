defmodule Sim808 do
  require Logger
  alias Circuits.UART

  @uart_device "ttyAMA0"
  @baud_rate 1200

  @doc """
  Open the UART and return its PID.
  """
  def open_uart do
    case UART.start_link() do
      {:ok, pid} ->
        case UART.open(pid, @uart_device, speed: @baud_rate, active: true) do
          :ok ->
            {:ok, pid}

          {:error, reason} ->
            {:error, reason}
        end

      {:error, reason} ->
        {:error, reason}
    end
  end

  def send_command(pid, command, delay \\ 500) do
    UART.write(pid, command <> "\r\n")
    Process.sleep(delay)
    :ok
  end

  def echo(pid) do
    send_command(pid, "AT")
  end

  def call(pid, phone_number) do
    send_command(pid, "ATD#{phone_number};")
  end

  def send_sms(pid, phone_number, message) do
    send_command(pid, "AT+CMGF=1", 1000)

    send_command(pid, "AT+CMGS=\"#{phone_number}\"", 1000)

    # UART.write(pid, message <> <<26>>)
    Circuits.UART.write(pid, message <> "\r\n\x1A")
    Logger.info("📨 SMS sent to #{phone_number}")
    Process.sleep(2000)
    :ok
  end

  def listen(pid) do
    receive do
      {:circuits_uart, @uart_device, msg} ->
        IO.puts("📡 UART response: #{msg}")
        listen(pid)
    after
      5000 ->
        :ok
    end
  end
end
