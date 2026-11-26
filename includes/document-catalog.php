<?php

function slugify(string $text): string
{
    return trim(strtolower(preg_replace('/[^a-z0-9]+/i', '-', $text)), '-');
}

function loadDatabaseDocumentCatalog(
    PDO $pdo,
    bool $includeInactive = false
): array
{
    $activeFilter = $includeInactive ? '' : 'WHERE d.is_active = 1 ';
    $statement = $pdo->query(
        'SELECT c.category_id, c.category_name, c.tab_label, c.sort_order ' .
        'AS category_sort_order, d.document_type_id, d.document_name, ' .
        'd.description, d.fee, d.card_name, d.hint, d.keywords, ' .
        'd.turnaround, d.unit, d.is_free_text, d.is_active, d.sort_order ' .
        'AS document_sort_order ' .
        'FROM document_types d ' .
        'LEFT JOIN document_categories c ON c.category_id = d.category_id ' .
        $activeFilter .
        'ORDER BY c.sort_order, d.sort_order, d.document_type_id'
    );
    $rows = $statement->fetchAll();
    $categories = [];
    $types = [];

    foreach ($rows as $row) {
        if ($row['category_id'] === null) {
            throw new UnexpectedValueException(
                'Active document type has no category: ' .
                $row['document_name']
            );
        }
        if ($row['card_name'] === null || $row['turnaround'] === null) {
            throw new UnexpectedValueException(
                'Document catalog metadata is incomplete: ' .
                $row['document_name']
            );
        }

        $categoryId = (int) $row['category_id'];
        $documentTypeId = (int) $row['document_type_id'];
        if (!isset($categories[$categoryId])) {
            $categories[$categoryId] = [
                'id' => slugify($row['category_name']),
                'name' => $row['category_name'],
                'tabLabel' => $row['tab_label'],
                'documents' => [],
            ];
        }

        $types[$documentTypeId] = [
            'id' => slugify(
                $row['category_name'] . ' ' . $row['document_name']
            ),
            'categoryId' => slugify($row['category_name']),
            'name' => $row['document_name'],
            'cardName' => $row['card_name'],
            'label' => $row['document_name'],
            'description' => $row['description'] ?? '',
            'fee' => (int) round((float) $row['fee']),
            'turnaround' => $row['turnaround'],
            'allowsUpload' => false,
            'requirements' => [],
            'unit' => $row['unit'],
            'includes' => [],
            'hint' => $row['hint'] ?? '',
            'keywords' => $row['keywords'] ?? '',
            'isFreeText' => (bool) $row['is_free_text'],
            'isActive' => (bool) $row['is_active'],
        ];
    }

    if (!$types) {
        return [];
    }

    $typeIds = array_keys($types);
    $placeholders = implode(',', array_fill(0, count($typeIds), '?'));
    $requirements = $pdo->prepare(
        "SELECT document_type_id, requirement_label, instruction, is_upload
         FROM document_type_requirements
         WHERE document_type_id IN ($placeholders)
         ORDER BY document_type_id, sort_order"
    );
    $requirements->execute($typeIds);

    foreach ($requirements->fetchAll() as $requirement) {
        $documentTypeId = (int) $requirement['document_type_id'];
        $types[$documentTypeId]['requirements'][] = [
            'label' => $requirement['requirement_label'],
            'note' => $requirement['instruction'],
        ];
        if ((bool) $requirement['is_upload']) {
            $types[$documentTypeId]['allowsUpload'] = true;
        }
    }

    $inclusions = $pdo->prepare(
        "SELECT document_type_id, included_document_name
         FROM document_type_inclusions
         WHERE document_type_id IN ($placeholders)
         ORDER BY document_type_id, sort_order"
    );
    $inclusions->execute($typeIds);

    foreach ($inclusions->fetchAll() as $inclusion) {
        $types[(int) $inclusion['document_type_id']]['includes'][] =
            $inclusion['included_document_name'];
    }

    foreach ($rows as $row) {
        $categoryId = (int) $row['category_id'];
        $documentTypeId = (int) $row['document_type_id'];
        $categories[$categoryId]['documents'][] = $types[$documentTypeId];
    }

    return array_values($categories);
}
