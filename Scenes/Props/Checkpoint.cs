using Godot;

// Bandeira de checkpoint: depois de tocá-la, o Player renasce aqui (regra da paleta: verde = "faz algo").
public partial class Checkpoint : Area3D
{
    // Conectado ao signal body_entered da própria Area3D
    private void OnBodyEntered(Node3D body)
    {
        if (body is Player player)
            player.RespawnPosition = GlobalPosition;
    }
}
