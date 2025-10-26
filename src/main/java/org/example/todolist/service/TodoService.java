package org.example.todolist.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.example.todolist.exception.ResourceNotFoundException;
import org.example.todolist.model.Todo;
import org.example.todolist.repository.TodoRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class TodoService {

    private final TodoRepository todoRepository;

    public List<Todo> getAllTodos() {
        log.info("Fetching all todos");
        return todoRepository.findAll();
    }

    public Todo getTodoById(Long id) {
        log.info("Fetching todo with id: {}", id);
        return todoRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Todo not found with id: " + id));
    }

    public List<Todo> getTodosByCompleted(Boolean completed) {
        log.info("Fetching todos by completed status: {}", completed);
        return todoRepository.findByCompleted(completed);
    }

    public List<Todo> getTodosByPriority(Todo.Priority priority) {
        log.info("Fetching todos by priority: {}", priority);
        return todoRepository.findByPriority(priority);
    }

    public List<Todo> searchTodosByTitle(String title) {
        log.info("Searching todos with title containing: {}", title);
        return todoRepository.findByTitleContainingIgnoreCase(title);
    }

    public Todo createTodo(Todo todo) {
        log.info("Creating new todo: {}", todo.getTitle());
        return todoRepository.save(todo);
    }

    public Todo updateTodo(Long id, Todo todoDetails) {
        log.info("Updating todo with id: {}", id);
        Todo todo = getTodoById(id);

        todo.setTitle(todoDetails.getTitle());
        todo.setDescription(todoDetails.getDescription());
        todo.setCompleted(todoDetails.getCompleted());
        todo.setPriority(todoDetails.getPriority());
        todo.setDueDate(todoDetails.getDueDate());

        return todoRepository.save(todo);
    }

    public void deleteTodo(Long id) {
        log.info("Deleting todo with id: {}", id);
        Todo todo = getTodoById(id);
        todoRepository.delete(todo);
    }

    public void deleteAllTodos() {
        log.info("Deleting all todos");
        todoRepository.deleteAll();
    }

    public long getTodoCount() {
        return todoRepository.count();
    }
}
