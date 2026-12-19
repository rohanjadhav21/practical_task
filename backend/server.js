require('dotenv').config();
const express = require('express');
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const cors = require('cors');

const User = require('./models/User');
const Task = require('./models/Task');
const auth = require('./middleware/auth');

const app = express();
app.use(cors());
app.use(express.json());

mongoose.connect(process.env.MONGO_URI)
  .then(() => console.log('MongoDB connected'))
  .catch(error => console.error('MongoDB error:', error.message));

app.get('/', (req, res) => res.json({ message: 'Task Manager API is running' }));

// Register
app.post('/api/register', async (req, res) => {
  try {
    const { name, email, password } = req.body;
    if (!name || !email || !password || password.length < 8) {
      return res.status(400).json({ message: 'Enter name, email and password (8+ characters)' });
    }
    const cleanEmail = email.toLowerCase().trim();
    if (await User.findOne({ email: cleanEmail })) {
      return res.status(409).json({ message: 'Email already registered' });
    }
    const hashed = await bcrypt.hash(password, 12);
    await User.create({ name: name.trim(), email: cleanEmail, password: hashed });
    res.status(201).json({ message: 'Registered successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Registration failed' });
  }
});

// Login
app.post('/api/login', async (req, res) => {
  try {
    const email = (req.body.email || '').toLowerCase().trim();
    const user = await User.findOne({ email }).select('+password');
    if (!user || !await bcrypt.compare(req.body.password || '', user.password)) {
      return res.status(401).json({ message: 'Invalid email or password' });
    }
    const token = jwt.sign({ id: user._id.toString() }, process.env.JWT_SECRET, { expiresIn: '7d' });
    res.json({ token, user: { id: user._id, name: user.name, email: user.email } });
  } catch (error) {
    res.status(500).json({ message: 'Login failed' });
  }
});

// Every task endpoint below is protected and scoped to the logged-in user.
app.get('/api/tasks', auth, async (req, res) => {
  try {
    const { search = '', status = 'all', priority = '' } = req.query;
    const filter = { userId: req.userId };
    if (search) {
      const safe = search.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
      filter.$or = [{ title: { $regex: safe, $options: 'i' } }, { description: { $regex: safe, $options: 'i' } }];
    }
    if (status === 'pending') filter.completed = false;
    if (status === 'completed') filter.completed = true;
    if (!['all', 'pending', 'completed'].includes(status)) return res.status(400).json({ message: 'Invalid status' });
    if (priority) {
      if (!['Low', 'Medium', 'High'].includes(priority)) return res.status(400).json({ message: 'Invalid priority' });
      filter.priority = priority;
    }
    const tasks = await Task.find(filter).sort({ dueDate: 1 });
    res.json(tasks);
  } catch (error) {
    res.status(500).json({ message: 'Could not load tasks' });
  }
});

app.post('/api/tasks', auth, async (req, res) => {
  try {
    const { title, description = '', priority = 'Medium', dueDate } = req.body;
    if (!title || !title.trim() || !dueDate || Number.isNaN(new Date(dueDate).getTime())) {
      return res.status(400).json({ message: 'Valid title and due date are required' });
    }
    if (!['Low', 'Medium', 'High'].includes(priority)) return res.status(400).json({ message: 'Invalid priority' });
    const task = await Task.create({ userId: req.userId, title: title.trim(), description, priority, dueDate });
    res.status(201).json(task);
  } catch (error) {
    res.status(400).json({ message: 'Could not create task' });
  }
});

app.put('/api/tasks/:id', auth, async (req, res) => {
  try {
    const allowed = {};
    for (const key of ['title', 'description', 'priority', 'dueDate']) {
      if (req.body[key] !== undefined) allowed[key] = req.body[key];
    }
    if (allowed.title !== undefined && !String(allowed.title).trim()) return res.status(400).json({ message: 'Title cannot be empty' });
    if (allowed.priority !== undefined && !['Low', 'Medium', 'High'].includes(allowed.priority)) return res.status(400).json({ message: 'Invalid priority' });
    if (allowed.dueDate !== undefined && Number.isNaN(new Date(allowed.dueDate).getTime())) return res.status(400).json({ message: 'Invalid due date' });
    const task = await Task.findOneAndUpdate(
      { _id: req.params.id, userId: req.userId },
      allowed, { new: true, runValidators: true }
    );
    if (!task) return res.status(404).json({ message: 'Task not found' });
    res.json(task);
  } catch (error) {
    res.status(400).json({ message: 'Could not update task' });
  }
});

app.patch('/api/tasks/:id/status', auth, async (req, res) => {
  try {
    if (typeof req.body.completed !== 'boolean') return res.status(400).json({ message: 'completed must be true or false' });
    const task = await Task.findOneAndUpdate(
      { _id: req.params.id, userId: req.userId },
      { completed: req.body.completed }, { new: true }
    );
    if (!task) return res.status(404).json({ message: 'Task not found' });
    res.json(task);
  } catch (error) {
    res.status(400).json({ message: 'Could not update task status' });
  }
});

app.delete('/api/tasks/:id', auth, async (req, res) => {
  try {
    const task = await Task.findOneAndDelete({ _id: req.params.id, userId: req.userId });
    if (!task) return res.status(404).json({ message: 'Task not found' });
    res.json({ message: 'Deleted successfully' });
  } catch (error) {
    res.status(400).json({ message: 'Invalid task ID' });
  }
});

// Profile
app.get('/api/profile', auth, async (req, res) => {
  const user = await User.findById(req.userId).select('-password');
  if (!user) return res.status(404).json({ message: 'User not found' });
  res.json(user);
});

app.put('/api/profile', auth, async (req, res) => {
  try {
    const updates = {};
    if (req.body.name !== undefined) {
      if (!req.body.name.trim()) return res.status(400).json({ message: 'Name required' });
      updates.name = req.body.name.trim();
    }
    if (req.body.email !== undefined) {
      const email = req.body.email.toLowerCase().trim();
      const exists = await User.findOne({ email, _id: { $ne: req.userId } });
      if (exists) return res.status(409).json({ message: 'Email already in use' });
      updates.email = email;
    }
    const user = await User.findByIdAndUpdate(req.userId, updates, { new: true }).select('-password');
    res.json(user);
  } catch (error) {
    res.status(400).json({ message: 'Could not update profile' });
  }
});

app.patch('/api/password', auth, async (req, res) => {
  try {
    const { oldPassword, newPassword } = req.body;
    if (!oldPassword || !newPassword || newPassword.length < 8) return res.status(400).json({ message: 'New password must be 8+ characters' });
    const user = await User.findById(req.userId).select('+password');
    if (!user || !await bcrypt.compare(oldPassword, user.password)) return res.status(400).json({ message: 'Current password is incorrect' });
    user.password = await bcrypt.hash(newPassword, 12);
    await user.save();
    res.json({ message: 'Password changed' });
  } catch (error) {
    res.status(500).json({ message: 'Could not change password' });
  }
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => console.log(`Server running on ${PORT}`));
