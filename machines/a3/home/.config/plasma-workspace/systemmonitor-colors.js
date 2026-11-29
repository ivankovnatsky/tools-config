// Alpha 0 hides the text-only face's colour bar before each sensor label.
var sensors = [
  "cpu/all/usage",
  "memory/physical/usedPercent",
  "disk/all/read",
  "disk/all/write",
  "network/all/download",
  "network/all/upload",
];

panels().forEach(function (panel) {
  panel.widgets("org.kde.plasma.systemmonitor").forEach(function (widget) {
    widget.currentConfigGroup = ["SensorColors"];
    sensors.forEach(function (sensor) {
      widget.writeConfig(sensor, "255,255,255,0");
    });
  });
});
