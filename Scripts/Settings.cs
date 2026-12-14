using Godot;

// Autoload: aplica as opções salvas assim que o jogo abre (antes de qualquer menu).
public partial class Settings : Node
{
    public override void _Ready() => Load();

    public void Load()
    {
        var cfg = new ConfigFile();
        if (cfg.Load("user://settings.cfg") != Error.Ok)
            return; // primeira vez: sem arquivo, ficam os padrões

        int bus = AudioServer.GetBusIndex("Master");
        AudioServer.SetBusVolumeDb(bus, (float)cfg.GetValue("audio", "master_db", 0f));

        bool fs = (bool)cfg.GetValue("video", "fullscreen", false);
        DisplayServer.WindowSetMode(fs
            ? DisplayServer.WindowMode.Fullscreen
            : DisplayServer.WindowMode.Windowed);
    }
}
