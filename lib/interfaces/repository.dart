abstract class Repository<T> {
  void add(T element);
  void delete(int id);
  void update(T element);
  T search(int id);
  List<T> getAll();
}
