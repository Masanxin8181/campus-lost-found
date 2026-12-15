/* =====================================================================
   校园失物招领平台 —— 前端交互脚本
   原生 JavaScript，无 jQuery 依赖（对应教案「AJAX / XMLHttpRequest」一节）
   ===================================================================== */
(function () {
    'use strict';

    var meta = document.querySelector('meta[name="app-ctx"]');
    var CTX = meta ? meta.getAttribute('content') : '';
    window.APP_CTX = CTX;

    /* ---------------- 提示条：手动关闭 + 6 秒自动淡出 ---------------- */
    document.querySelectorAll('.flash').forEach(function (flash) {
        var close = flash.querySelector('.close');
        if (close) {
            close.addEventListener('click', function () {
                flash.remove();
            });
        }
        setTimeout(function () {
            flash.style.transition = 'opacity .4s, transform .4s';
            flash.style.opacity = '0';
            flash.style.transform = 'translateY(-6px)';
            setTimeout(function () {
                flash.remove();
            }, 420);
        }, 6000);
    });

    /* ---------------- 验证码点击刷新 ---------------- */
    document.querySelectorAll('[data-captcha]').forEach(function (img) {
        img.style.cursor = 'pointer';
        img.addEventListener('click', function () {
            img.src = img.getAttribute('data-captcha') + '?_=' + Date.now();
        });
    });

    /* ---------------- 危险操作二次确认 ---------------- */
    document.addEventListener('submit', function (event) {
        var form = event.target;
        var message = form.getAttribute('data-confirm');
        if (message && !window.confirm(message)) {
            event.preventDefault();
        }
    });

    /* ---------------- 批量勾选 ---------------- */
    var checkAll = document.getElementById('checkAll');
    if (checkAll) {
        checkAll.addEventListener('change', function () {
            document.querySelectorAll('input[name="ids"]').forEach(function (box) {
                box.checked = checkAll.checked;
            });
        });
    }

    /* ---------------- 图片上传（XMLHttpRequest 异步提交） ---------------- */
    var fileInput = document.getElementById('imageFile');
    if (fileInput) {
        var preview = document.getElementById('imagePreview');
        var hidden = document.getElementById('imageUrl');
        var clearBtn = document.getElementById('imageClear');

        var renderPreview = function (url) {
            if (!preview) return;
            if (url) {
                preview.innerHTML = '<img src="' + url + '" alt="物品图片"/><button type="button" class="clear" id="imageClear">×</button>';
                bindClear();
            } else {
                preview.innerHTML = '<span>🖼️</span>';
            }
        };

        var bindClear = function () {
            var btn = document.getElementById('imageClear');
            if (!btn) return;
            btn.addEventListener('click', function (event) {
                event.preventDefault();
                if (hidden) hidden.value = '';
                renderPreview('');
            });
        };

        fileInput.addEventListener('change', function () {
            if (!fileInput.files || !fileInput.files.length) return;
            var file = fileInput.files[0];
            if (file.size > 5 * 1024 * 1024) {
                window.alert('图片不能超过 5MB');
                fileInput.value = '';
                return;
            }

            var data = new FormData();
            data.append('file', file);

            var xhr = new XMLHttpRequest();
            xhr.open('POST', CTX + '/upload', true);
            xhr.onreadystatechange = function () {
                if (xhr.readyState !== 4) return;
                var res;
                try {
                    res = JSON.parse(xhr.responseText);
                } catch (e) {
                    window.alert('上传失败，请稍后重试');
                    return;
                }
                if (res.ok) {
                    if (hidden) hidden.value = res.url;
                    renderPreview(res.url);
                } else {
                    window.alert(res.message || '上传失败');
                    fileInput.value = '';
                }
            };
            xhr.send(data);
        });

        if (clearBtn) {
            bindClear();
        }
    }

    /* ---------------- 留言字数统计 ---------------- */
    var msgArea = document.getElementById('msgContent');
    if (msgArea) {
        var counter = document.getElementById('msgCounter');
        var update = function () {
            if (counter) counter.textContent = msgArea.value.length + ' / 500';
        };
        msgArea.addEventListener('input', update);
        update();
    }
})();
