using Godot;

// Câmera que acompanha um alvo (o Player) mantendo sempre a mesma distância.
public partial class CameraFollow : Camera3D
{
    [Export] public Node3D Target;                          // quem seguir
    [Export] public Vector3 Offset = new(0, 2.5f, 18f);     // posição da câmera em relação ao alvo
    [Export] public float Smoothing = 5f;                   // maior = alcança o alvo mais rápido

    public override void _Ready()
    {
        Position = Target.GlobalPosition + Offset; // começa já no lugar, sem "viajar" até o alvo
    }

    // No _PhysicsProcess, no mesmo ritmo do Player: evita tremedeira
    public override void _PhysicsProcess(double delta)
    {
        Vector3 desejada = Target.GlobalPosition + Offset;
        Position = Position.Lerp(desejada, Smoothing * (float)delta);
    }
}
