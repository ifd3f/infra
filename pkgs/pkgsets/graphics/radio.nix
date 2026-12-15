{
  description = "Radio";

  selector =
    ps:
    with ps;
    lib.optionals ps.stdenv.hostPlatform.isLinux [
      chirp
      dmrconfig
      # gnuradio # TODO: disabled bc of pyqtgraph bork in 26.11
      hackrf
      qdmr
      sdrpp
      soapysdr-with-plugins
      wsjtx
      wsjtz
    ];

  allowCollisions = true;
}
