using Godot;

// Câmera que acompanha um alvo (o Player) mantendo sempre a mesma distância.
public partial class CameraFollow : Camera3D
{
    [Export] public Node3D Target;                          // quem seguir
    [Export] public Vector3 Offset = new(0, 2.5f, 18f);     // posição da câmera em relação ao alvo
    [Export] public float Smoothing = 5f;                   // maior = alcança o alvo mais rápido

    // Limites da fase: a câmera não mostra o "lado de fora" das paredes nem o fundo dos buracos
    [Export] public float LimitLeft = 6f;
    [Export] public float LimitRight = 74f;
    [Export] public float LimitBottom = 2f;

    public override void _Ready()
    {
        Position = Limitar(Target.GlobalPosition + Offset); // começa já no lugar, sem "viajar" até o alvo
    }

    // No _PhysicsProcess, no mesmo ritmo do Player: evita tremedeira
    public override void _PhysicsProcess(double delta)
    {
        Vector3 desejada = Limitar(Target.GlobalPosition + Offset);
        Position = Position.Lerp(desejada, Smoothing * (float)delta);
    }

    private Vector3 Limitar(Vector3 p)
    {
        p.X = Mathf.Clamp(p.X, LimitLeft, LimitRight);
        p.Y = Mathf.Max(p.Y, LimitBottom);
        return p;
    }
}
