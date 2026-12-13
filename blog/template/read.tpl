<!-- Hero d'article pleine largeur (titre + métadonnées + photo atmosphérique) -->
<header class="blog-article-hero evo-plugin-hero"{% IF item.getImg() %} style="background-image: linear-gradient(135deg, rgba(11, 16, 27, 0.84) 0%, rgba(15, 23, 42, 0.76) 55%, rgba(180, 83, 9, 0.58) 100%), url('{{item.getImgUrl}}'); background-size: cover; background-position: center;"{% ENDIF %}>
	<div class="evo-plugin-hero__inner">
		<div class="evo-plugin-hero__topline">
			<a href="{{runPlugin.getPublicUrl}}" class="evo-plugin-hero__pill" style="text-decoration: none;">
				<i class="fa-solid fa-arrow-left"></i> {{Lang.blog.back-to-list}}
			</a>
			{% IF count(categories) > 0 %}
				{% FOR cat IN categories %}
					<a href="{{cat.url}}" class="evo-plugin-hero__badge" style="text-decoration: none;">{{cat.label}}</a>
				{% ENDFOR %}
			{% ENDIF %}
		</div>
		<h1 class="evo-plugin-hero__title">{{item.getName}}</h1>
		<p class="evo-plugin-hero__subtitle">
			<i class="fa-regular fa-calendar"></i> {{formattedDate}}
			{% IF updatedDate %}
				· <i class="fa-solid fa-rotate-right"></i> {{updatedDate}}
			{% ENDIF %}
			{% IF canReadFull && runPlugin.getConfigVal("comments") && item.getCommentsOff == false %}
				·
				<a href="#comments" style="color: inherit; text-decoration: underline;">
				{% IF newsManager.countComments() == 0 %}
					{{Lang.blog.comments.none-comments}}
				{% ELSEIF newsManager.countComments() == 1 %}
					{{Lang.blog.comments-one-comment}}
				{% ELSE %}
					{{Lang.blog.comments-nb-comments(newsManager.countComments())}}
				{% ENDIF %}
				</a>
			{% ENDIF %}
		</p>
	</div>
</header>

<article class="blog-article-editorial blog-article-editorial-card">
	{% IF isDraft %}
		<div class="alert alert-warning" style="margin-bottom: 1.25rem;">
			<i class="fa-solid fa-pen-ruler"></i> <strong>Mode Brouillon :</strong> Cet article est masqué aux visiteurs publics (aperçu administrateur uniquement).
		</div>
	{% ENDIF %}
	{% IF isScheduled %}
		<div class="alert alert-warning" style="margin-bottom: 1.25rem;">
			<i class="fa-solid fa-clock"></i> <strong>Publication programmée :</strong> Cet article reste masqué aux visiteurs et sera automatiquement publié le {{ item.getReadablePublishedDate() }}.
		</div>
	{% ENDIF %}
	{% IF item.getImg() %}
		<figure class="blog-article-featured">
			<img class="featured" src="{{item.getImgUrl}}" alt="{{item.getName}}"/>
		</figure>
	{% ENDIF %}
	<div class="blog-article-prose">
		{{TOC}}
		{{generatedHtml}}
	</div>

	<section class="blog-share-section">
		<div class="blog-share-label">
			<i class="fa-solid fa-share-nodes"></i> Vous avez aimé cet article ? Partagez-le !
		</div>
		<div class="blog-share-actions">
			<a class="btn-facebook-share" 
			   target="_blank" 
			   rel="noopener noreferrer" 
			   href="{{ fb_share_url }}"
			   aria-label="Partager cet article sur Facebook">
				<i class="fa-brands fa-facebook"></i> Partager sur Facebook
			</a>
			<button type="button" 
			        class="btn-copy-link"
			        onclick="vbCopyLink(window.location.href, this)"
			        title="Copier le lien direct vers cet article">
				<i class="fa-solid fa-link"></i> <span>Copier le lien</span>
			</button>
		</div>
	</section>
	{% IF afterArticleHtml %}
		<section class="blog-after-article-hook">
			{{ afterArticleHtml | raw }}
		</section>
	{% ENDIF %}
	{% IF runPlugin.getConfigVal("displayAuthor") %}
		<footer>
			<div class='blog-author'>
				<div class='blog-avatar'>
					<img src='{{runPlugin.getConfigVal("authorAvatar")}}' alt='{{runPlugin.getConfigVal("authorName")}}'/>
				</div>
				<div class='blog-infos'>
					<div class='blog-infos-name'>
						<span>{{runPlugin.getConfigVal("authorName")}}</span>
					</div>
					<div class='blog-infos-bio'>
						{{htmlspecialchars_decode(runPlugin.getConfigVal("authorBio"))}}
					</div>
				</div>
			</div>
		</footer>
	{% ENDIF %}
</article>
{% IF canReadFull && runPlugin.getConfigVal("comments") && item.getCommentsOff == false %}
	<section id="comments">
		<header>
			<div class="item-head">
				<h2>{{Lang.blog-comments}}</h2>
			</div>
		</header>
		{% IF newsManager.countComments(item.getId) == 0 %}
			<p>{{Lang.blog.there-is-no-comment}}</p>
		{% ELSE %}
			<ul class="comments-list">
				{% FOR k, v IN newsManager.getComments() %}
					{{v. show}}
				{% ENDFOR %}
			</ul>
		{% ENDIF %}
		<div id="comments-add-container">
			<div id="comments-add-respond">
				<h2 id="comments-title" data-title="{{Lang.blog.comments.add-comment}}">{{Lang.blog.comments.add-comment}}</h2>
				<form method="post" action="{{commentSendUrl}}">
					{{SHOW.tokenField}}
					<button id="comments-cancel-respond" class="small" title="{{Lang.blog.comments.cancel-response}}" aria-label="{{Lang.blog.comments.cancel-response}}"><i class="fa-solid fa-xmark"></i></button>
					<input type="hidden" name="id" value="{{item.getId}}"/>
					<input type="hidden" name="commentParentId" id="commentParentId" value="0"/>
					<input type="hidden" name="back" value="{{item.getUrl}}"/>
					{% if not isUserLogged %}
						<p>
							<label for="author">{{Lang.blog.comments-name}}</label><br>
							<input class="spam-protection" type="text" name="_author" value=""/>
							<input type="text" name="author" id="author" required="required"/>
						</p>
						<p>
							<label for="authorEmail">{{Lang.blog.comments-mail}}</label><br><input type="email" name="authorEmail" id="authorEmail" required="required"/></p>
						<p>
						<p>
							<label for="authorWebsite">{{Lang.blog.comments-website}}</label><br><input type="url" name="authorWebsite" id="authorWebsite"/></p>
					{% endif %}
					<p>
						<label for="commentContent">{{Lang.blog.comments-content}}</label>
						<textarea name="commentContent" id="commentContent" required="required"></textarea>
					</p>
					{% if not isUserLogged %}
						{% if antispam %}
							{{antispamField|raw}}
						{% endif %}
					{% endif %}
					<p><input type="submit" value="{{Lang.blog.comments.send}}"/></p>
				</form>
			</div>
		</div>
	</section>
{% ENDIF %}