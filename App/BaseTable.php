<?php

namespace App;

use PDO;

abstract class BaseTable implements DatabaseWrapper
{
    protected PDO $pdo;
    protected string $table;

    public function __construct(PDO $pdo)
    {
        $this->pdo = $pdo;
    }

    /**
     * Поиск по id
     */
    public function find(int $id): array
    {
        $stmt = $this->pdo->prepare("SELECT * FROM {$this->table} WHERE id = :id");
        $stmt->execute(['id' => $id]);
        $result = $stmt->fetch(PDO::FETCH_ASSOC);

        return $result ?: [];
    }

    /**
     * Вставка новой записи
     */
    public function insert(array $tableColumns, array $values): array
    {
        $columns = implode(', ', $tableColumns);
        $placeholders = ':' . implode(', :', $tableColumns);

        $sql = "INSERT INTO {$this->table} ($columns) VALUES ($placeholders)";
        $stmt = $this->pdo->prepare($sql);

        $params = array_combine($tableColumns, $values);
        $stmt->execute($params);

        $id = (int)$this->pdo->lastInsertId();
        return $this->find($id);
    }

    /**
     * Обновление записи по id
     */
    public function update(int $id, array $values): array
    {
        $sets = [];
        foreach ($values as $column => $value) {
            $sets[] = "$column = :$column";
        }
        $setString = implode(', ', $sets);

        $sql = "UPDATE {$this->table} SET $setString WHERE id = :id";
        $stmt = $this->pdo->prepare($sql);

        $params = $values;
        $params['id'] = $id;
        $stmt->execute($params);

        return $this->find($id);
    }

    /**
     * Удаление по id
     */
    public function delete(int $id): bool
    {
        $stmt = $this->pdo->prepare("DELETE FROM {$this->table} WHERE id = :id");
        $stmt->execute(['id' => $id]);

        return $stmt->rowCount() > 0;
    }

    /**
     * Фильтрованный список (звёздочка)
     */
    public function get(array $filters): array
    {
        $sql = "SELECT * FROM {$this->table}";
        $params = [];

        if (!empty($filters)) {
            $conditions = [];
            foreach ($filters as $column => $value) {
                $conditions[] = "$column = :$column";
                $params[$column] = $value;
            }
            $sql .= ' WHERE ' . implode(' AND ', $conditions);
        }

        $stmt = $this->pdo->prepare($sql);
        $stmt->execute($params);

        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }
}