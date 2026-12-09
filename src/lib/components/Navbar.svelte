<script>
  let { user, busy = false, onlogout } = $props();
</script>

<nav class="navbar navbar-dark bg-dark">
  <div class="container d-flex flex-wrap gap-2">
    <span class="navbar-brand mb-0 fw-semibold">Product Manager</span>
    {#if user}
      <div class="d-flex align-items-center flex-wrap gap-3">
        <span class="text-white small text-break">{user.email}</span>
        <button class="btn btn-outline-light btn-sm" onclick={onlogout} disabled={busy}>
          {busy ? 'Cerrando...' : 'Cerrar sesión'}
        </button>
      </div>
    {/if}
  </div>
</nav>
