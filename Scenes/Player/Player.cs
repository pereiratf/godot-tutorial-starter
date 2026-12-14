using Godot;

public partial class Player : CharacterBody3D
{
    [Export] public float Speed = 5f;        // metros/segundo
    [Export] public float JumpForce = 11.5f; // velocidade inicial do pulo (~3,3 m de altura)
    [Export] public float Gravity = 20f;     // metros/segundo²; no 3D o Y aponta para CIMA

    // Onde o Player reaparece depois de um dano (começa onde ele nasceu)
    public Vector3 RespawnPosition;

    // Logo depois de um dano, o Player fica invencível por um tempo (o Timer InvincibleTimer)
    public bool IsInvincible { get; set; }

    // Sem vidas: o Player para de responder e toca a animação de morte
    public bool IsDead { get; private set; }

    // Chegou ao fim da fase: para de responder e comemora
    public bool HasWon { get; private set; }

    private Node3D _visual;
    private AnimationPlayer _anim;
    private Timer _invincibleTimer;
    private Vector3 _velocity;

    public override void _Ready()
    {
        _visual = GetNode<Node3D>("Visual");
        _anim = GetNode<AnimationPlayer>("Visual/AnimationPlayer");
        _invincibleTimer = GetNode<Timer>("InvincibleTimer");
        RespawnPosition = GlobalPosition;
    }

    // Chamado por quem machuca (espinhos, serras...)
    public void TakeDamage()
    {
        if (IsInvincible || IsDead)
            return; // acabou de tomar dano (ou já morreu): ignora

        GameManager.Instance.LoseLife();
        if (GameManager.Instance.Lives <= 0)
        {
            Die();
            return;
        }

        IsInvincible = true;
        _invincibleTimer.Start();
        _anim.Play("hurt");
        Respawn();
    }

    // Impulso vindo de fora (mola). Grava direto no Velocity: o _PhysicsProcess relê no próximo quadro.
    public void Bounce(float force)
    {
        Velocity = new Vector3(Velocity.X, force, 0);
    }

    // "async": o método pode esperar (await) sem travar o jogo
    private async void Die()
    {
        IsDead = true;
        _visual.Visible = true;
        _anim.Play("death");

        // Espera a animação (1,5 s) e só então troca de cena
        await ToSignal(GetTree().CreateTimer(1.5), SceneTreeTimer.SignalName.Timeout);
        if (IsInsideTree()) // a cena pode ter sido fechada nesse meio-tempo
            GameManager.Instance.GameOver();
    }

    public async void Win()
    {
        if (HasWon || IsDead)
            return;
        HasWon = true;
        _visual.Visible = true;
        _visual.RotationDegrees = Vector3.Zero; // vira de frente para a câmera
        _anim.Play("victory");

        await ToSignal(GetTree().CreateTimer(2.5), SceneTreeTimer.SignalName.Timeout);
        if (IsInsideTree())
            GameManager.Instance.Victory();
    }

    public void Respawn()
    {
        if (IsDead)
            return;
        GlobalPosition = RespawnPosition;
        Velocity = Vector3.Zero;
    }

    // Conectado ao signal timeout do InvincibleTimer
    private void OnInvincibleTimerTimeout()
    {
        IsInvincible = false;
    }

    public override void _PhysicsProcess(double delta)
    {
        if (IsDead || HasWon)
            return; // fim de partida: o Player não responde mais

        _velocity = Velocity;  // relê o estado que o MoveAndSlide resolveu

        // 1. Gravidade só no ar: puxa o Y para baixo (negativo)
        if (!IsOnFloor())
            _velocity.Y -= Gravity * (float)delta;

        // 2. Movimento horizontal: -1 (esquerda) .. 1 (direita), só no eixo X
        float direction = Input.GetAxis("move_left", "move_right");
        _velocity.X = direction * Speed;

        // 3. Pulo: só no instante em que a tecla desce, e só a partir do chão
        if (Input.IsActionJustPressed("jump") && IsOnFloor())
            _velocity.Y = JumpForce;

        Velocity = _velocity;  // grava de volta
        MoveAndSlide();        // move o corpo e resolve as colisões
        UpdateAnimations(direction);
    }

    private void UpdateAnimations(float direction)
    {
        // No 3D não existe FlipH: giramos o modelo em torno do Y.
        // +90° olha para a direita (+X), -90° para a esquerda (-X).
        if (direction != 0)
            _visual.RotationDegrees = new Vector3(0, direction > 0 ? 90 : -90, 0);

        // Invencível: o modelo pisca (some e aparece a cada 0,1 s)
        _visual.Visible = !IsInvincible || Time.GetTicksMsec() / 100 % 2 == 0;

        // Enquanto a animação de dano toca, ela tem prioridade
        if (_anim.CurrentAnimation == "hurt")
            return;

        // Uma animação por estado. Play() com a mesma animação não reinicia.
        if (IsOnFloor())
            _anim.Play(direction != 0 ? "run" : "idle");
        else
            _anim.Play(Velocity.Y > 0 ? "jump" : "fall");
    }
}
