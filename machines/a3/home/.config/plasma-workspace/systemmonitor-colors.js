// local.textonly.compact is shipped under ~/.local/share/ksysguard/sensorfaces.
// Labels are Nerd Font glyphs (md-cpu_64_bit, md-memory, md-harddisk, md-web).
var sensors = {
  "cpu/all/usage": "\u{F0EE0}",
  "memory/physical/usedPercent": "\u{F035B}",
  "disk/all/read": "\u{F02CA}↓",
  "disk/all/write": "↑",
  "network/all/download": "\u{F059F}\u2009↓",
  "network/all/upload": "↑",
};

panels().forEach(function (panel) {
  panel.widgets("org.kde.plasma.systemmonitor").forEach(function (widget) {
    widget.currentConfigGroup = ["Appearance"];
    widget.writeConfig("chartFace", "local.textonly.compact");
    Object.keys(sensors).forEach(function (sensor) {
      widget.currentConfigGroup = ["SensorColors"];
      widget.writeConfig(sensor, "255,255,255,0");
      widget.currentConfigGroup = ["SensorLabels"];
      widget.writeConfig(sensor, sensors[sensor]);
    });
  });
});
