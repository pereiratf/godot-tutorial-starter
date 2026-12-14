using Godot;

// Zona invisível embaixo da fase: quem cai no buraco volta para o último checkpoint.
public partial class KillZone : Area3D
{
    private void OnBodyEntered(Node3D body)
    {
        if (body is Player player)
        {
            player.TakeDamage(); // perde uma vida (se não estiver invencível)...
            player.Respawn();    // ...mas volta SEMPRE, mesmo invencível: senão cairia para sempre
        }
    }
}
