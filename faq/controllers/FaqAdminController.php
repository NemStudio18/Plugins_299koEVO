<?php

use Core\Controllers\AdminController;
use Core\Responses\AdminResponse;
use Utils\Show;
use Core\Lang;
use Utils\Util;
use Faq\Entities\FaqManager;
use Faq\Entities\FaqQuestion;

/**
 * @copyright (C) 2025, 299Ko
 * @license https://www.gnu.org/licenses/gpl-3.0.en.html GPLv3
 * @author Maxence Cauderlier <mx.koder@gmail.com>
 * 
 * @package 299Ko https://github.com/299Ko/299ko
 */
defined('ROOT') OR exit('No direct script access allowed');

class FaqAdminController extends AdminController
{
    public function list()
    {
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($this->user);
        if (!$evaluator->canAccess(new \Core\Navigation\GenericResource('faq:admin'), $ctx)) {
            Show::msg(Lang::get('core-not-authorized'), 'error');
            $this->core->redirect($this->router->generate('admin-home'));
            return;
        }

        $faqManager = new FaqManager();
        $questions = $faqManager->getQuestions();

        $this->runPlugin->setMainTitle(Lang::get('faq-admin.list-title'));
        $this->runPlugin->setTitleTag(Lang::get('faq-admin.list-title'));

        $response = new AdminResponse();
        $tpl = $response->createPluginTemplate('faq', 'admin-list');

        $questionsData = [];
        foreach ($questions as $q) {
            $questionsData[] = [
                'id' => $q->getId(),
                'question' => $q->getQuestion(),
                'answer' => $q->getAnswer(),
                'category' => $q->getCategory(),
                'order' => $q->getOrder(),
                'votes' => $q->getVotes(),
                'active' => $q->isActive(),
                'date' => Util::FormatDate($q->getDate(), 'en', 'fr')
            ];
        }

        $categories = $faqManager->getCategories();
        $rawCategories = $this->runPlugin->getConfigVal('categories');
        $configCategories = is_array($rawCategories) ? $rawCategories : (json_decode($rawCategories ?: '[]', true) ?: []);

        $tpl->set('questions', $questionsData);
        $tpl->set('categories', array_unique(array_merge($categories, $configCategories)));
        $tpl->set('token', $this->user->token);
        
        $response->addTemplate($tpl);
        return $response;
    }

    public function edit($id = null)
    {
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($this->user);
        if (!$evaluator->canAccess(new \Core\Navigation\GenericResource('faq:admin'), $ctx)) {
            Show::msg(Lang::get('core-not-authorized'), 'error');
            return $this->list();
        }
        $faqManager = new FaqManager();
        $question = ($id !== null && $id !== '') ? $faqManager->create($id) : new FaqQuestion();

        if (!$question) {
            Show::msg(Lang::get('core-item-not-found'), 'error');
            return $this->list();
        }

        $this->runPlugin->setMainTitle($id ? Lang::get('faq-admin.edit-title') : Lang::get('faq-admin.add-title'));
        $this->runPlugin->setTitleTag($this->runPlugin->getMainTitle());

        $response = new AdminResponse();
        $tpl = $response->createPluginTemplate('faq', 'admin-edit');

        $categories = $faqManager->getCategories();
        $rawCategories = $this->runPlugin->getConfigVal('categories');
        $configCategories = is_array($rawCategories) ? $rawCategories : (json_decode($rawCategories ?: '[]', true) ?: []);
        $allCategories = array_unique(array_merge($categories, $configCategories));
        sort($allCategories);

        $tpl->set('question', $question);
        $tpl->set('categories', $allCategories);
        $tpl->set('saveUrl', $this->router->generate('faq-admin-save'));
        $tpl->set('token', $this->user->token);
        
        $response->addTemplate($tpl);
        return $response;
    }

    public function save()
    {
        $__csrf = $_POST['_csrf'] ?? ($_POST['csrf_token'] ?? ($_POST['token'] ?? null));
        if (!\Core\Security\Csrf::validate($__csrf, false)) {
            if (class_exists('\Utils\Show')) {
                \Utils\Show::msg("Session expirée ou jeton de sécurité invalide. Veuillez réessayer.", 'error');
            }
            return $this->list();
        }

        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($this->user);
        if (!$evaluator->canAccess(new \Core\Navigation\GenericResource('faq:admin'), $ctx)) {
            Show::msg(Lang::get('core-not-authorized'), 'error');
            return $this->list();
        }

        $questionText = trim((string) ($_POST['question'] ?? ''));
        $answerRaw = (string) ($_POST['answer'] ?? '');
        if ($questionText === '' || trim(strip_tags($answerRaw)) === '') {
            Show::msg("La question et la réponse sont obligatoires.", 'error');
            return $this->edit($_POST['id'] ?? null);
        }

        $faqManager = new FaqManager();
        
        $id = trim((string) ($_POST['id'] ?? ''));
        $question = $id !== '' ? $faqManager->create($id) : new FaqQuestion();

        if (!$question) {
            Show::msg(Lang::get('core-item-not-found'), 'error');
            return $this->list();
        }

        $question->setQuestion($questionText);
        $question->setAnswer($this->core->callHook('beforeSaveEditor', $answerRaw));
        $question->setCategory($_POST['category'] ?? '');
        $question->setOrder(intval($_POST['order'] ?? 0));
        $question->setActive(isset($_POST['active']) ? '1' : '0');

        if ($id !== '') {
            $question->setId($id);
        }

        if ($faqManager->saveQuestion($question)) {
            Show::msg(Lang::get('core-changes-saved'), 'success');
        } else {
            Show::msg(Lang::get('core-changes-not-saved'), 'error');
        }

        $this->core->redirect($this->router->generate('faq-admin-list'));
        return $this->list();
    }

    public function delete($id)
    {
        $evaluator = \Core\Navigation\AccessPolicyEvaluator::getInstance();
        $ctx = new \Core\Navigation\ConditionContext($this->user);
        if (!$evaluator->canAccess(new \Core\Navigation\GenericResource('faq:admin'), $ctx)) {
            Show::msg(Lang::get('core-not-authorized'), 'error');
            return $this->list();
        }

        $__csrf = $_POST['_csrf'] ?? ($_POST['csrf_token'] ?? ($_POST['token'] ?? null));
        if (!\Core\Security\Csrf::validate($__csrf, false)) {
            Show::msg(Lang::get('core-invalid-token'), 'error');
            return $this->list();
        }

        $faqManager = new FaqManager();
        if ($faqManager->deleteQuestion($id)) {
            Show::msg(Lang::get('faq-admin.delete-success'), 'success');
        } else {
            Show::msg(Lang::get('faq-admin.delete-error'), 'error');
        }

        $this->core->redirect($this->router->generate('faq-admin-list'));
        return $this->list();
    }
}

