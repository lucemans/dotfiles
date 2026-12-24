let
  inherit (import ./topology.nix) hubPort zone;
in {
  hosts = {
    v3x-teapot = {
      publicKey = "8FDbnPsRkbhl/Req/KfND0pT3+6aoNjohiOiAUlXFGc=";
      endpoint = "wg.${zone}:${toString hubPort}";
      lanAddress = "10.0.0.227";
      address = "100.127.0.127";
    };
    v3x-fighter = {
      publicKey = "/XYyaxvqHkggVsh8/tJSZBs6LuYk82CVhSGxYeKstj4=";
      address = "100.127.0.103";
      lan = true;
    };
    v3x-patch = {
      publicKey = "VtK/Fz0FGKxPLBTVn7bhhM6eIQpL5mlC1H+c7GE7rGQ=";
      address = "100.127.0.104";
    };
    v3x-prototype = {
      publicKey = "cMShVsxa70NeFiN2rInXgedWGXIUwecIEHVUvIj7GEg=";
      address = "100.127.0.69";
    };
    v3x-facebook = {
      publicKey = "EDAREqutTpvurJuyBcx5A1irkWKGGE5+FEeMejrSYWY=";
      address = "100.127.0.42";
    };
    v3x-mission = {
      publicKey = "a1tn/2rRUEDHMx0nJINy8znyDCmpqCKFftalNxSJwDU=";
      address = "100.127.0.60";
      lan = true;
    };
    v3x-watch = {
      publicKey = "Gfq2r+6fM+idiiSrU0JSbB/L237iQptvvOsnTcN+fAg=";
      address = "100.127.0.99";
      lan = true;
    };
    v3x-mediabus = {
      publicKey = "Dh3rA5kpQF1Zl9x8xXblQRAgX+VFYRcJa7i7daq/4UI=";
      address = "100.127.0.11";
      lan = true;
    };
    v3x-b1 = {
      publicKey = "ClfVgAM5blGyKjubpsboHts5qL5jDOD3gM3S1ZexARo=";
      address = "100.127.10.1";
      group = "f1";
    };
    v3x-b2 = {
      publicKey = "srF6rfRQdpBOI2f4ln7+yyiRl0uvw10j+h66eB0mhyI=";
      address = "100.127.10.2";
      group = "f1";
    };
    v3x-b3 = {
      publicKey = "0+C7MGm5DoP+bkCJKtLuCOQHhOZHuMLDSZj5HnxvNBM=";
      address = "100.127.10.3";
      group = "f1";
    };
    v3x-b4 = {
      publicKey = "N4RizZYS3xH9hElskFUH5Ho9/w3Y/79vBnim1d3P9io=";
      address = "100.127.10.4";
      group = "f1";
    };
    v3x-line = {
      publicKey = "O7FY5DfLXXLqpJqV2M8axT5a8lC6QUaGHP+sH9stWDY=";
      address = "100.127.10.10";
      group = "f0";
    };
    v3x-tan = {
      publicKey = "j4DzO7Wq7Y9vSY+36FzVr8e2HmVlqZJkDWDUWtAcx0E=";
      address = "100.127.10.11";
      group = "f2";
    };
    v3x-son = {
      publicKey = "e63ms4WhjteP6WpotdsG5kehSiY9xqO0ABu6fTJiiSI=";
      address = "100.127.10.12";
      group = "f2";
    };
    v3x-lix = {
      publicKey = "EVvVcEWdxN2yhc8X3pJhreYG20CB0Za7p1Scoq6R+Q0=";
      address = "100.127.10.13";
      group = "f2";
    };
    v3x-frog = {
      publicKey = "hAC39RwPtmBVEmobwbeQaDklCxffxXG5sgql80DLV3w=";
      address = "100.127.10.14";
      group = "f2";
    };
    v3x-scrooge = {
      publicKey = "87aDoA6UsK6mN+ckshFQxn2o/lGA/V06dzg+mS0m0Qs=";
      address = "100.127.10.15";
      group = "f2";
    };
    v3x-pink = {
      publicKey = "RzPKF2SxsBa5r6AiGoRO/RhT0jrifdeawSwSKtGxWyQ=";
      address = "100.127.10.25";
    };
    v3x-peter = {
      publicKey = "i4upDF4Qtb9jEnNH+pr9gju+7WJytTjxQGDiVNmevDY=";
      address = "100.127.10.26";
    };
    v3x-missiondos = {
      publicKey = "RbLDhFXCVHZoHAmhDrEWsCCWQXjODwNgOHf9S1kcmm0=";
      address = "100.127.10.27";
      lan = true;
    };
  };
}
