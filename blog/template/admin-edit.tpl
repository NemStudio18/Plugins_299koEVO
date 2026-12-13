<form method="post" id="mainForm" action="{ ROUTER.generate("admin-blog-save-post") }" enctype="multipart/form-data">
    {{SHOW.tokenField}}
    <input type="hidden" name="id" value="{{news.getId()}}" />
    <input type="hidden" name="imgId" value="{{news.getImg()}}" />

    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; margin-bottom:14px;">
        <a class="button secondary outline" href="{ ROUTER.generate("admin-blog-list") }">
            <i class="fa-solid fa-arrow-left"></i> {{Lang.blog-posts-list}}
        </a>
        {% IF news.getId() %}
        <a class="button primary outline" target="_blank" rel="noopener" href="{{news.getUrl()}}">
            <i class="fa-solid fa-eye"></i> {{Lang.blog-see}}
        </a>
        {% ENDIF %}
    </div>

    <div class='tabs-container'>
        <ul class="tabs-header">
            <li class="default-tab"><i class="fa-solid fa-file-pen"></i> {{Lang.blog-content}}</li>
            <li><i class="fa-regular fa-newspaper"></i> {{Lang.blog-intro}}</li>
            <li><i class="fa-regular fa-thumbs-up"></i> {{Lang.blog-seo}}</li>
            <li><i class="fa-solid fa-heading"></i> {{Lang.blog-title}}</li>
            <li><i class="fa-solid fa-sliders"></i> {{Lang.blog-settings}}</li>
            <li><i class="fa-regular fa-image"></i> {{Lang.blog-featured-img}}</li>
        </ul>
        <ul class="tabs">
            <li class="tab">
                {{contentEditor}}
            </li>
            <li class="tab">
                <label for="intro">{{Lang.blog-intro-content}}</label><br>
                <textarea name="intro" id="intro" class="editor">{%HOOK.beforeEditEditor(news.getIntro())%}</textarea><br>
                {{filemanagerDisplayManagerButton("intro")}}
            </li>
            <li class="tab">
                <div class='form'>
                    <p style="margin-bottom: 1rem;">
                        <label for="seoTitle">Titre SEO (balise &lt;title&gt;, optionnel)</label>
                        <input type="text" name="seoTitle" id="seoTitle" value="{{news.getSEOTitle()}}" placeholder="Laisser vide pour utiliser le titre de l'article" />
                    </p>
                    <label for="seoDesc">{{Lang.blog-seo-content}}</label>
                    <div class='tooltip'>
                        <span id='seoDescDesc'>{{Lang.blog-seo-content-tooltip}}</span>
                    </div>
                    <textarea name="seoDesc" id="seoDesc" aria-describedby="seoDescDesc">{{news.getSEODesc()}}</textarea>
                    <div id='seoDescProgress'></div>
                    <div id='seoDescCounter'></div>
                    <script>
                        function refreshSEODescCounter() {
                            var length = document.getElementById('seoDesc').value.length;
                            var progress = document.getElementById('seoDescProgress');
                            document.getElementById('seoDescCounter').innerHTML = length + ' caractère(s)';
                            if (length <= 100 || length > 250) {
                                progress.classList.remove("good", "care");
                                progress.classList.add("warning");
                            } else if (length <= 160) {
                                progress.classList.remove("good", "warning");
                                progress.classList.add("care");
                            } else {
                                progress.classList.remove("care", "warning");
                                progress.classList.add("good");
                            }
                            progress.style.width = (100 / 250 * length) + "%";
                        }

                        document.addEventListener("DOMContentLoaded", function () {
                            refreshSEODescCounter();
                        });
                        document.getElementById('seoDesc').addEventListener('keyup', function () {
                            refreshSEODescCounter();
                        });
                        document.getElementById('seoDesc').addEventListener('paste', function () {
                            refreshSEODescCounter();
                        });
                    </script>
                </div>                    
            </li>
            <li class='tab'>
                <label for="name">{{Lang.blog-title}}</label><br>
                <input type="text" name="name" id="name" value="{{news.getName()}}" required="required" />
                <label for="date">{{Lang.blog-date}}</label><br>
                <input placeholder="{{Lang.blog-date-placeh}}" type="datetime-local" name="date" id="date" value="{{news.getHtmlDatetime()}}" required="required" />
            </li>
            <li class='tab'>
                <h4>{{Lang.blog-settings-post}}</h4>
                <p>
                    <input {% if news.getdraft() %}checked{% endif %} type="checkbox" name="draft" id="draft"/>
                    <label for="draft">{{Lang.blog-do-not-publish}}</label>
                </p>
                {% IF runPlugin.getConfigVal("comments") %}
                    <p>
                        <input {% IF news.getCommentsOff() %}checked{% ENDIF %} type="checkbox" name="commentsOff" id="commentsOff"/>
                        <label for="commentsOff">{{Lang.blog-disable-comments-once}}</label>
                    </p>
                {% ENDIF %}
                <h4>{{Lang.blog-categories}}</h4>
                {{categoriesManager.outputAsCheckbox(news.getId())}}

                <h4>{{Lang.blog-affect-new-category}}</h4>
                <div class="input-field">
                    <label class="active" for="category-add-label">{{Lang.blog.categories.categoryName}}</label>
                    <input type="text" name="category-add-label" id="category-add-label"/>
                    <label for="category-add-parentId">{{Lang.blog.categories.categoryParent}}</label>
                    {{categoriesManager.outputAsSelectOne(0, "category-add-parentId")}}
                </div>

                <div class="blog-access-restrictions-section mt-medium" style="border-top: 1px solid var(--mu-border-color, #e2e8f0); padding-top: 1rem; margin-top: 1.5rem;">
                    <h4><i class="fa-solid fa-user-lock"></i> Restrictions d'accès (Groupes VIP)</h4>
                    <p class="font-small color-muted" style="margin-bottom: 0.75rem;">
                        Laissez décoché pour que l'article soit <strong>public et accessible à tous</strong>. Si vous cochez un ou plusieurs groupes, seuls les membres de ces groupes (et les administrateurs) pourront lire l'article complet.
                    </p>
                    <div class="blog-groups-checklist" style="display: flex; flex-direction: column; gap: 0.5rem;">
                        {% for group in userGroups %}
                            <label style="display: flex; align-items: center; gap: 0.5rem; cursor: pointer; font-size: 0.95rem;">
                                <input type="checkbox" name="allowedGroups[]" value="{{ group.getSlug() }}" {% if in_array(group.getSlug(), allowedGroups) %}checked{% endif %} />
                                <span><strong>{{ group.getName() }}</strong> <span class="color-muted font-small">({{ group.getSlug() }})</span></span>
                            </label>
                        {% endfor %}
                    </div>
                </div>

                <div class="mt-medium" style="border-top: 1px solid var(--mu-border-color, #e2e8f0); padding-top: 1rem; margin-top: 1.5rem;">
                    <h4><i class="fa-solid fa-location-dot"></i> Géolocalisation optionnelle</h4>
                    <p class="font-small color-muted" style="margin-bottom: 0.75rem;">
                        Coordonnées GPS optionnelles du lieu associé à l'article (utilisées par les extensions compatibles pour afficher des contenus à proximité).
                    </p>
                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 0.75rem;">
                        <div>
                            <label for="blog_lat">Latitude</label>
                            <input type="number" step="any" name="lat" id="blog_lat" value="{{ news.getLat() }}" placeholder="ex: 47.0810" />
                        </div>
                        <div>
                            <label for="blog_lon">Longitude</label>
                            <input type="number" step="any" name="lon" id="blog_lon" value="{{ news.getLon() }}" placeholder="ex: 2.3988" />
                        </div>
                    </div>
                </div>
                </div>
            </li>
            <li class='tab'>
                <h4>{{Lang.blog-featured-img}}</h4>
                <div id="news-image-container">
                    <section id="news-image-fields">
                        <header>{{Lang.blog-featured-img-select-title}}</header>
                        <label for="news-image">{{Lang.blog-featured-img-url}}</label>
                        <input type="text" id="news-image" name="news-image" oninput="blogDisplayPreview()" value="{{news.getImg()}}">
                        <div class="blog-img-actions">
                            {{filemanagerDisplayManagerButton("news-image", "depuis les fichiers")}}
                            {% IF hasGalerie %}
                                <a class="button" data-fancybox data-type="ajax" href="{{ ROUTER.generate('admin-galerie-selector', {'token': token}) }}"><i class="fa-solid fa-images"></i> depuis la galerie</a>
                            {% ENDIF %}
                            <button type="button" class="button alert small" id="news-image-clear" onclick="blogClearImage()">
                                <i class="fa-solid fa-xmark"></i> Retirer
                            </button>
                        </div>
                    </section>
                    <section id="news-image-preview-container">
                        <header>{{Lang.blog-featured-img-preview}}</header>
                        <div id="news-image-preview"></div>
                    </section>
                </div>
            </li>
        </ul>
    </div>
    <p><button id="mainSubmit" type="submit" class="floating" title='{{Lang.save}}'><i class="fa-regular fa-floppy-disk"></i></button></p>
</form>

<script>
    function blogDisplayPreview() {
        var input = document.getElementById('news-image');
        var preview = document.getElementById('news-image-preview');
        var clearBtn = document.getElementById('news-image-clear');
        if (!input || !preview) return;
        var raw = input.value.trim();
        if (!raw) {
            preview.innerHTML = '<span class="blog-no-img">Aucune image sélectionnée</span>';
            if (clearBtn) clearBtn.style.display = 'none';
            return;
        }
        var src = raw;
        if (!/^https?:\/\//i.test(raw) && !raw.startsWith('/')) {
            if (!raw.startsWith('data/')) {
                src = '/data/upload/blog/' + raw;
            } else {
                src = '/' + raw;
            }
        }
        preview.innerHTML = '';
        var img = document.createElement('img');
        img.src = src;
        img.alt = raw;
        preview.appendChild(img);
        if (clearBtn) clearBtn.style.display = 'inline-flex';
    }

    function blogClearImage() {
        var input = document.getElementById('news-image');
        if (input) {
            input.value = '';
            blogDisplayPreview();
        }
    }

    blogDisplayPreview();
</script>