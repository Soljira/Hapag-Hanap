<?php
/**
 * asset('css/home2.css', '../')  ->  "../css/home2.css?v=1733562000"
 *
 * Adds the file's last-modified time to the URL, so browsers re-download a stylesheet or
 * script as soon as it changes instead of showing an old cached copy.
 */
function asset(string $path, string $base = ''): string
{
    $file  = dirname(__DIR__) . '/' . $path;
    $stamp = is_file($file) ? filemtime($file) : time();
    return $base . $path . '?v=' . $stamp;
}
