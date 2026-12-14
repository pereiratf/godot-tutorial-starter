using Godot;

// Linha de chegada: o Player comemora e o jogo vai para a tela de vitória.
public partial class Goal : Area3D
{
    private void OnBodyEntered(Node3D body)
    {
        if (body is Player player)
            player.Win();
    }
}
