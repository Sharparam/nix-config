{ __findFile, ... }:
{
  den.aspects.solaire = {
    includes = [
      <programs/rust-motd>
    ];
    nixos = {
      programs.rust-motd.components = [
        { command = "cat ${./motd.txt}"; }
        { uptime._props.prefix = "Up"; }
        { fail2ban._children = [ { jail = "sshd"; } ]; }
        {
          last-login._children = [
            {
              user._props = {
                username = "sharparam";
                num-logins = 2;
              };
            }
          ];
        }
        { load-avg._props.format = "Load (1, 5, 15 min.): {one:.02}, {five:.02}, {fifteen:.02}"; }
        { last-run = { }; }
      ];
    };
  };
}
