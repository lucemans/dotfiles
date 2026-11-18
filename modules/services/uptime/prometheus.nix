_: let
  inherit (import ../../network/hosts.nix) hosts;
  meshHosts = ["v3x-fighter" "v3x-teapot" "v3x-watch"];
  metricTargets = port:
    [
      {
        targets = ["127.0.0.1:${toString port}"];
        labels.instance = "v3x-mission";
      }
    ]
    ++ map (name: {
      targets = ["${hosts.${name}.address}:${toString port}"];
      labels.instance = name;
    })
    meshHosts;
in {
  services.prometheus = {
    enable = true;
    listenAddress = "127.0.0.1";
    retentionTime = "30d";
    extraFlags = ["--enable-feature=promql-experimental-functions"];
    scrapeConfigs = [
      {
        job_name = "node";
        static_configs = metricTargets 9100;
      }
      {
        job_name = "smartctl";
        static_configs = metricTargets 9633;
      }
      {
        job_name = "gatus";
        static_configs = [
          {
            targets = ["127.0.0.1:8080"];
          }
        ];
      }
      {
        job_name = "indexer-price";
        scheme = "https";
        static_configs = [
          {
            targets = ["price.indexer.rs"];
          }
        ];
      }
      {
        job_name = "snmp-rack";
        metrics_path = "/snmp";
        params = {
          auth = ["openviro"];
          module = ["rack_environment"];
        };
        static_configs = [
          {
            targets = ["10.0.0.145"];
          }
        ];
        relabel_configs = [
          {
            source_labels = ["__address__"];
            target_label = "__param_target";
          }
          {
            source_labels = ["__param_target"];
            target_label = "instance";
          }
          {
            target_label = "__address__";
            replacement = "127.0.0.1:9116";
          }
        ];
      }
    ];
  };
}
