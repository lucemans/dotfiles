_: {
  services.prometheus.exporters.snmp = {
    enable = true;
    listenAddress = "127.0.0.1";
    configuration = {
      auths.openviro = {
        community = "public";
        version = 1;
      };
      modules.rack_environment = {
        walk = [
          "1.3.6.1.2.1.99.1.1.1.4.0"
          "1.3.6.1.2.1.99.1.1.2.4.0"
          "1.3.6.1.2.1.99.1.2.1.4.0"
          "1.3.6.1.2.1.99.1.2.2.4.0"
        ];
        metrics = [
          {
            name = "rack_top_temperature_celsius";
            oid = "1.3.6.1.2.1.99.1.1.1.4.0";
            type = "gauge";
            help = "Server rack top temperature in Celsius.";
            scale = 0.01;
          }
          {
            name = "rack_top_humidity_percent";
            oid = "1.3.6.1.2.1.99.1.1.2.4.0";
            type = "gauge";
            help = "Server rack top relative humidity percentage.";
            scale = 0.001;
          }
          {
            name = "rack_bottom_temperature_celsius";
            oid = "1.3.6.1.2.1.99.1.2.1.4.0";
            type = "gauge";
            help = "Server rack bottom temperature in Celsius.";
            scale = 0.01;
          }
          {
            name = "rack_bottom_humidity_percent";
            oid = "1.3.6.1.2.1.99.1.2.2.4.0";
            type = "gauge";
            help = "Server rack bottom relative humidity percentage.";
            scale = 0.001;
          }
        ];
      };
    };
  };
}
