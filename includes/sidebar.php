<?php
/**
 * Shared sidebar. Set $base before including it:
 *   ''    for pages in the project root   (home.php, contact-us.php)
 *   '../' for pages inside a sub-folder   (profile/, recipes/)
 * Styles: css/sidebar.css
 */
$base = $base ?? '';
?>
<div class="sidebar">
    <img src="<?= $base ?>hapaglogo.jpg" alt="Hapag-Hanap" class="logo">

    <nav class="icon-container" aria-label="Main">
        <a href="<?= $base ?>home.php" title="Home"><img src="<?= $base ?>assets/icons/home.png" alt="Home" class="icon"></a>
        <a href="<?= $base ?>profile/profile.php" title="Profile"><img src="<?= $base ?>assets/icons/person.png" alt="Profile" class="icon"></a>
        <a href="<?= $base ?>recipes/recipe-list.php" title="Recipes"><img src="<?= $base ?>assets/icons/recipe.png" alt="Recipes" class="icon"></a>
    </nav>

    <a href="<?= $base ?>logout.php" class="exit-icon" title="Log out"><img src="<?= $base ?>assets/icons/exit.png" alt="Log out"></a>
</div>
